import { createServerFn } from "@tanstack/react-start";
import { createClient } from "@supabase/supabase-js";
import { z } from "zod";

const PLATFORM_ADMIN_EMAIL = "faber.alexsandro2011@gmail.com";
const PLATFORM_ADMIN_USER_ID = "e03a79a1-e4f3-44a1-b22c-c258463a936e";

/**
 * Removes only the platform administrator's TOTP factors after the owner
 * has authenticated with the account's first factor through the recovery flow.
 * The secret key never leaves this server function.
 */
export const resetPlatformAdminTotp = createServerFn({ method: "POST" })
  .inputValidator((value) => z.object({ accessToken: z.string().min(20) }).parse(value))
  .handler(async ({ data }) => {
    const token = data.accessToken;
    if (token.split(".").length !== 3) {
      return { ok: false as const, error: "Sessão de recuperação inválida. Solicite um novo link." };
    }

    const url = process.env.SAAS_CONTROL_SUPABASE_URL ?? process.env.VITE_SAAS_CONTROL_SUPABASE_URL;
    const publishableKey = process.env.SAAS_CONTROL_SUPABASE_PUBLISHABLE_KEY ?? process.env.VITE_SAAS_CONTROL_SUPABASE_PUBLISHABLE_KEY;
    const secretKey = process.env.SAAS_CONTROL_SUPABASE_SECRET_KEY;
    if (!url || !publishableKey || !secretKey) {
      console.error("[Admin MFA recovery] Server credentials are not configured.");
      return { ok: false as const, error: "Recuperação indisponível: configuração segura do servidor incompleta." };
    }

    const auth = createClient(url, publishableKey, {
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });
    const { data: claimsData, error: claimsError } = await auth.auth.getClaims(token);
    const claims = claimsData?.claims as Record<string, unknown> | undefined;
    if (
      claimsError ||
      claims?.email !== PLATFORM_ADMIN_EMAIL ||
      claims?.sub !== PLATFORM_ADMIN_USER_ID ||
      claims?.aal !== "aal1"
    ) {
      return { ok: false as const, error: "A validação da identidade administrativa não foi concluída. Nenhum autenticador foi removido." };
    }

    const admin = createClient(url, secretKey, {
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });
    const { data: factorData, error: listError } = await admin.auth.admin.mfa.listFactors({
      userId: PLATFORM_ADMIN_USER_ID,
    });
    if (listError) {
      console.error("[Admin MFA recovery] Could not list factors:", listError.code);
      return { ok: false as const, error: "Não foi possível consultar os autenticadores. Nenhuma alteração foi feita." };
    }

    const totpFactors = factorData?.factors?.filter((factor) => factor.factor_type === "totp") ?? [];
    for (const factor of totpFactors) {
      const { error } = await admin.auth.admin.mfa.deleteFactor({
        userId: PLATFORM_ADMIN_USER_ID,
        id: factor.id,
      });
      if (error) {
        console.error("[Admin MFA recovery] Could not remove TOTP factor:", error.code);
        return { ok: false as const, error: "A remoção do autenticador não foi concluída. Entre em contato com o suporte técnico antes de tentar novamente." };
      }
    }

    return { ok: true as const, removed: totpFactors.length };
  });
