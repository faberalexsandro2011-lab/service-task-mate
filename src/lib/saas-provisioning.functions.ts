import { createServerFn } from "@tanstack/react-start";
import { createClient } from "@supabase/supabase-js";
import { z } from "zod";

const PLATFORM_ADMIN_EMAIL = "faber.alexsandro2011@gmail.com";

export const requestTenantProvisioning = createServerFn({ method: "POST" })
  .inputValidator((value) => z.object({ empresaId: z.string().uuid(), accessToken: z.string().min(20) }).parse(value))
  .handler(async ({ data }) => {
    const token = data.accessToken;
    if (!token || token.split(".").length !== 3) {
      return { ok: false as const, error: "Sessão administrativa ausente. Entre novamente." };
    }

    const url = process.env.SAAS_CONTROL_SUPABASE_URL ?? process.env.VITE_SAAS_CONTROL_SUPABASE_URL;
    const publishableKey = process.env.SAAS_CONTROL_SUPABASE_PUBLISHABLE_KEY ?? process.env.VITE_SAAS_CONTROL_SUPABASE_PUBLISHABLE_KEY;
    const secretKey = process.env.SAAS_CONTROL_SUPABASE_SECRET_KEY;
    if (!url || !publishableKey || !secretKey) {
      console.error("[SaaS provisioning] Server configuration is incomplete.");
      return { ok: false as const, error: "Provisionamento indisponível: falta configurar as credenciais seguras do servidor." };
    }

    const authClient = createClient(url, publishableKey, {
      global: { headers: { Authorization: `Bearer ${token}` } },
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });
    const { data: authData, error: authError } = await authClient.auth.getClaims(token);
    const claims = authData?.claims as Record<string, unknown> | undefined;
    if (authError || claims?.email !== PLATFORM_ADMIN_EMAIL || claims?.aal !== "aal2" || typeof claims.sub !== "string") {
      return { ok: false as const, error: "Acesso negado. Administrador da plataforma com MFA AAL2 é obrigatório." };
    }

    const admin = createClient(url, secretKey, {
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });
    const idempotencyKey = `tenant-provisioning:${data.empresaId}:request-v1`;
    const { data: result, error } = await admin.rpc("saas_solicitar_provisionamento_atomico", {
      p_empresa_id: data.empresaId,
      p_ator_id: claims.sub,
      p_idempotency_key: idempotencyKey,
    });
    if (error || !result || result.ok !== true || typeof result.event_id !== "string") {
      console.error("[SaaS provisioning] Atomic request failed:", error?.code);
      return { ok: false as const, error: "Não foi possível registrar a solicitação e sua auditoria. Nenhuma implantação foi iniciada." };
    }
    return {
      ok: true as const,
      repeated: result.repeated === true,
      eventId: result.event_id,
      status: result.status,
      message: result.repeated === true
        ? "Já existe uma solicitação registrada para esta empresa. Nenhum projeto foi criado."
        : "Solicitação e auditoria registradas na mesma transação. Nenhum projeto Supabase foi criado.",
    };
  });


export const listTenantProvisioningEvents = createServerFn({ method: "POST" })
  .inputValidator((value) => z.object({ accessToken: z.string().min(20) }).parse(value))
  .handler(async ({ data }) => {
    const token = data.accessToken;
    if (token.split(".").length !== 3) {
      return { ok: false as const, error: "Sessão administrativa ausente. Entre novamente." };
    }

    const url = process.env.SAAS_CONTROL_SUPABASE_URL ?? process.env.VITE_SAAS_CONTROL_SUPABASE_URL;
    const publishableKey = process.env.SAAS_CONTROL_SUPABASE_PUBLISHABLE_KEY ?? process.env.VITE_SAAS_CONTROL_SUPABASE_PUBLISHABLE_KEY;
    const secretKey = process.env.SAAS_CONTROL_SUPABASE_SECRET_KEY;
    if (!url || !publishableKey || !secretKey) {
      return { ok: false as const, error: "Credenciais seguras do servidor não configuradas." };
    }

    const authClient = createClient(url, publishableKey, {
      global: { headers: { Authorization: `Bearer ${token}` } },
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });
    const { data: authData, error: authError } = await authClient.auth.getClaims(token);
    const claims = authData?.claims as Record<string, unknown> | undefined;
    if (authError || claims?.email !== PLATFORM_ADMIN_EMAIL || claims?.aal !== "aal2" || typeof claims.sub !== "string") {
      return { ok: false as const, error: "Acesso negado. Administrador com MFA AAL2 é obrigatório." };
    }

    const admin = createClient(url, secretKey, {
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });
    const { data: events, error } = await admin
      .from("eventos_provisionamento")
      .select("id,empresa_id,tipo,status,tentativa,mensagem_segura,iniciado_em,finalizado_em,empresa:empresas(nome_exibicao,slug)")
      .order("iniciado_em", { ascending: false })
      .limit(50);

    if (error) {
      console.error("[SaaS provisioning] Queue read failed:", error.code);
      return { ok: false as const, error: "Não foi possível consultar a fila de implantação." };
    }

    return { ok: true as const, events: events ?? [] };
  });


export const reviewTenantProvisioning = createServerFn({ method: "POST" })
  .inputValidator((value) => z.object({
    eventId: z.string().uuid(),
    decision: z.enum(["aprovar", "rejeitar"]),
    accessToken: z.string().min(20),
  }).parse(value))
  .handler(async ({ data }) => {
    const token = data.accessToken;
    if (token.split(".").length !== 3) {
      return { ok: false as const, error: "Sessão administrativa ausente. Entre novamente." };
    }

    const url = process.env.SAAS_CONTROL_SUPABASE_URL ?? process.env.VITE_SAAS_CONTROL_SUPABASE_URL;
    const publishableKey = process.env.SAAS_CONTROL_SUPABASE_PUBLISHABLE_KEY ?? process.env.VITE_SAAS_CONTROL_SUPABASE_PUBLISHABLE_KEY;
    const secretKey = process.env.SAAS_CONTROL_SUPABASE_SECRET_KEY;
    if (!url || !publishableKey || !secretKey) {
      return { ok: false as const, error: "Credenciais seguras do servidor não configuradas." };
    }

    const authClient = createClient(url, publishableKey, {
      global: { headers: { Authorization: `Bearer ${token}` } },
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });
    const { data: authData, error: authError } = await authClient.auth.getClaims(token);
    const claims = authData?.claims as Record<string, unknown> | undefined;
    if (authError || claims?.email !== PLATFORM_ADMIN_EMAIL || claims?.aal !== "aal2" || typeof claims.sub !== "string") {
      return { ok: false as const, error: "Acesso negado. Administrador com MFA AAL2 é obrigatório." };
    }

    const admin = createClient(url, secretKey, {
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });
    const { data: result, error } = await admin.rpc("saas_revisar_provisionamento_atomico", {
      p_event_id: data.eventId,
      p_decisao: data.decision,
      p_ator_id: claims.sub,
    });
    if (error || !result || result.ok !== true || typeof result.status !== "string") {
      console.error("[SaaS provisioning] Atomic review failed:", error?.code);
      return { ok: false as const, error: "Não foi possível concluir a análise e sua auditoria na mesma transação. Atualize a fila e tente novamente." };
    }
    const message = data.decision === "aprovar"
      ? "Solicitação validada e auditada. Nenhum projeto Supabase foi criado."
      : "Solicitação rejeitada e auditada. Nenhum projeto Supabase foi criado.";
    return { ok: true as const, status: result.status, message };
  });


export const checkTenantProvisioningReadiness = createServerFn({ method: "POST" })
  .inputValidator((value) => z.object({ eventId: z.string().uuid(), accessToken: z.string().min(20) }).parse(value))
  .handler(async ({ data }) => {
    const token = data.accessToken;
    if (token.split(".").length !== 3) return { ok: false as const, error: "Sessão administrativa ausente. Entre novamente." };
    const url = process.env.SAAS_CONTROL_SUPABASE_URL ?? process.env.VITE_SAAS_CONTROL_SUPABASE_URL;
    const publishableKey = process.env.SAAS_CONTROL_SUPABASE_PUBLISHABLE_KEY ?? process.env.VITE_SAAS_CONTROL_SUPABASE_PUBLISHABLE_KEY;
    const secretKey = process.env.SAAS_CONTROL_SUPABASE_SECRET_KEY;
    if (!url || !publishableKey || !secretKey) return { ok: false as const, error: "Credenciais seguras do servidor não configuradas." };

    const authClient = createClient(url, publishableKey, {
      global: { headers: { Authorization: `Bearer ${token}` } },
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });
    const { data: authData, error: authError } = await authClient.auth.getClaims(token);
    const claims = authData?.claims as Record<string, unknown> | undefined;
    if (authError || claims?.email !== PLATFORM_ADMIN_EMAIL || claims?.aal !== "aal2" || typeof claims.sub !== "string") {
      return { ok: false as const, error: "Acesso negado. Administrador com MFA AAL2 é obrigatório." };
    }

    const admin = createClient(url, secretKey, { auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false } });
    const { data: event, error: eventError } = await admin.from("eventos_provisionamento")
      .select("id,empresa_id,tipo,status").eq("id", data.eventId).maybeSingle();
    if (eventError || !event || event.tipo !== "solicitacao_manual_assistida" || event.status !== "aprovado") {
      return { ok: false as const, error: "A verificação exige uma solicitação aprovada e ainda válida." };
    }

    const { data: empresa, error: empresaError } = await admin.from("empresas")
      .select("id,status").eq("id", event.empresa_id).maybeSingle();
    const { data: assinatura, error: assinaturaError } = await admin.from("assinaturas")
      .select("id,status,plano:planos(ativo)").eq("empresa_id", event.empresa_id)
      .in("status", ["trial", "ativa"]).order("created_at", { ascending: false }).limit(1).maybeSingle();
    const commercialOk = !empresaError && !!empresa && empresa.status !== "suspensa" && empresa.status !== "encerrada"
      && !assinaturaError && !!assinatura && (assinatura.plano as { ativo?: boolean } | null)?.ativo === true;

    const checks = [
      { key: "solicitacao", label: "Solicitação aprovada", passed: true, detail: "Aprovação administrativa encontrada na fila." },
      { key: "comercial", label: "Empresa e assinatura", passed: commercialOk, detail: commercialOk ? "Empresa elegível e plano ativo encontrados." : "Empresa ou assinatura precisa de revisão." },
      { key: "credenciais", label: "Credenciais técnicas de controle", passed: Boolean(url && publishableKey && secretKey), detail: "Credenciais do banco de controle disponíveis no servidor." },
      { key: "custos", label: "Custos e capacidade", passed: false, detail: "Pendente de consulta atualizada de preços, região, limites e faturamento." },
      { key: "tenant-secrets", label: "Credencial de criação de projetos", passed: false, detail: "Não configurada; deverá ser adicionada como segredo server-side após aprovação específica." },
      { key: "isolamento", label: "Schema, RLS e isolamento", passed: false, detail: "Pendente de revisão técnica e testes negativos entre empresas." },
      { key: "autorizacao-final", label: "Autorização final de criação", passed: false, detail: "Exige confirmação humana separada com custo, região e recursos apresentados." },
    ];
    return { ok: true as const, ready: false as const, checks, message: "Verificação concluída. Existem etapas pendentes; nenhuma instância foi criada." };
  });


export const saveSaasAdminMutation = createServerFn({ method: "POST" })
  .inputValidator((value) => z.object({
    action: z.enum(["empresa", "plano", "assinatura"]),
    entityId: z.string().uuid().nullable(),
    payload: z.record(z.unknown()),
    accessToken: z.string().min(20),
  }).parse(value))
  .handler(async ({ data }) => {
    const token = data.accessToken;
    if (token.split(".").length !== 3) {
      return { ok: false as const, error: "Sessão administrativa ausente. Entre novamente." };
    }
    const url = process.env.SAAS_CONTROL_SUPABASE_URL ?? process.env.VITE_SAAS_CONTROL_SUPABASE_URL;
    const publishableKey = process.env.SAAS_CONTROL_SUPABASE_PUBLISHABLE_KEY ?? process.env.VITE_SAAS_CONTROL_SUPABASE_PUBLISHABLE_KEY;
    const secretKey = process.env.SAAS_CONTROL_SUPABASE_SECRET_KEY;
    if (!url || !publishableKey || !secretKey) {
      return { ok: false as const, error: "Credenciais seguras do servidor não configuradas." };
    }
    const authClient = createClient(url, publishableKey, {
      global: { headers: { Authorization: `Bearer ${token}` } },
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });
    const { data: authData, error: authError } = await authClient.auth.getClaims(token);
    const claims = authData?.claims as Record<string, unknown> | undefined;
    if (authError || claims?.email !== PLATFORM_ADMIN_EMAIL || claims?.aal !== "aal2" || typeof claims.sub !== "string") {
      return { ok: false as const, error: "Acesso negado. Administrador da plataforma com MFA AAL2 é obrigatório." };
    }
    const admin = createClient(url, secretKey, {
      auth: { persistSession: false, autoRefreshToken: false, detectSessionInUrl: false },
    });
    const rpcByAction = {
      empresa: { name: "saas_admin_salvar_empresa", args: { p_payload: data.payload, p_ator_id: claims.sub } },
      plano: { name: "saas_admin_salvar_plano", args: { p_payload: data.payload, p_plano_id: data.entityId, p_ator_id: claims.sub } },
      assinatura: { name: "saas_admin_salvar_assinatura", args: { p_payload: data.payload, p_assinatura_id: data.entityId, p_ator_id: claims.sub } },
    } as const;
    const operation = rpcByAction[data.action];
    const { data: result, error } = await admin.rpc(operation.name, operation.args as never);
    if (error || !result || result.ok !== true || typeof result.id !== "string") {
      console.error("[SaaS admin] Atomic mutation failed:", error?.code);
      return { ok: false as const, error: error?.code === "23505"
        ? "Já existe um registro com esse identificador."
        : "Não foi possível salvar a alteração e sua auditoria na mesma transação." };
    }
    return { ok: true as const, id: result.id };
  });
