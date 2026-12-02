import { createServerFn } from "@tanstack/react-start";
import { createClient } from "@supabase/supabase-js";
import { z } from "zod";

const PLATFORM_ADMIN_EMAIL = "faber.alexsandro2011@gmail.com";
const PLATFORM_ADMIN_USER_ID = "e03a79a1-e4f3-44a1-b22c-c258463a936e";

/**
 * Consumes the one-time recovery token on the server, verifies the exact
 * platform-admin identity, updates its password, and only then removes TOTP.
 * The service/secret key never leaves this server function.
 */
export const resetPlatformAdminTotp = createServerFn({ method: "POST" })
  .inputValidator((value) => z.object({
    tokenHash: z.string().min(20).max(512),
    password: z.string().min(12).max(128),
  }).parse(value))
  .handler(async ({ data }) => {
    const url = process.env.SAAS_CONTROL_SUPABASE_URL ?? process.env.VITE_SAAS_CONTROL_SUPABASE_URL;
    const publishableKey = process.env.SAAS_CONTROL_SUPABASE_PUBLISHABLE_KEY ?? process.env.VITE_SAAS_CONTROL_SUPABASE_PUBLISHABLE_KEY;
    const secretKey = process.env.SAAS_CONTROL_SUPABASE_SECRET_KEY;
    if (!url || !publishableKey || !secretKey) {
      console.error("[Admin MFA recovery] Server credentials are not configured.");
      return { ok: false as const, error: "Recuperação indisponível: configuração segura do servidor incompleta." };
    }

    // Verify the one-time recovery token itself. A normal AAL1 password
    // session is deliberately not accepted as proof of recovery.
    const verifier = createClient(url, publishableKey, {
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });
    const { data: verified, error: verifyError } = await verifier.auth.verifyOtp({
      token_hash: data.tokenHash,
      type: "recovery",
    });
    const verifiedEmail = verified.user?.email?.toLowerCase();
    if (
      verifyError ||
      verifiedEmail !== PLATFORM_ADMIN_EMAIL ||
      verified.user?.id !== PLATFORM_ADMIN_USER_ID
    ) {
      return { ok: false as const, error: "O link de recuperação é inválido, expirou ou não pertence à conta administrativa autorizada." };
    }

    const admin = createClient(url, secretKey, {
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });

    const { error: passwordError } = await admin.auth.admin.updateUserById(PLATFORM_ADMIN_USER_ID, {
      password: data.password,
    });
    if (passwordError) {
      console.error("[Admin MFA recovery] Password update failed:", passwordError.code);
      return { ok: false as const, error: "O Supabase não aceitou a atualização da senha. Nenhum autenticador foi removido." };
    }

    const { data: factorData, error: listError } = await admin.auth.admin.mfa.listFactors({
      userId: PLATFORM_ADMIN_USER_ID,
    });
    if (listError) {
      console.error("[Admin MFA recovery] Could not list factors:", listError.code);
      return { ok: false as const, error: "A senha foi atualizada, mas não foi possível consultar os autenticadores. A troca de MFA ficou pendente." };
    }

    const totpFactors = factorData?.factors?.filter((factor) => factor.factor_type === "totp") ?? [];
    for (const factor of totpFactors) {
      const { error } = await admin.auth.admin.mfa.deleteFactor({
        userId: PLATFORM_ADMIN_USER_ID,
        id: factor.id,
      });
      if (error) {
        console.error("[Admin MFA recovery] Could not remove TOTP factor:", error.code);
        return { ok: false as const, error: "A senha foi atualizada, mas a remoção do autenticador não foi concluída. A recuperação precisa de intervenção técnica." };
      }
    }

    return { ok: true as const, removed: totpFactors.length };
  });
