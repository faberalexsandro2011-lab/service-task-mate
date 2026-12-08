import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const reply = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), { status, headers: { ...cors, "Content-Type": "application/json" } });

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });
  if (req.method !== "POST") return reply({ ok: false, error: "Método não permitido." }, 405);
  const url = Deno.env.get("SUPABASE_URL");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  const authHeader = req.headers.get("Authorization") ?? "";
  const token = authHeader.startsWith("Bearer ") ? authHeader.slice(7) : "";
  if (!url || !serviceKey || !token) return reply({ ok: false, error: "Autenticação ou configuração ausente." }, 401);

  const auth = createClient(url, Deno.env.get("SUPABASE_ANON_KEY") ?? serviceKey, { auth: { persistSession: false } });
  const { data: authData, error: authError } = await auth.auth.getUser(token);
  if (authError || !authData.user) return reply({ ok: false, error: "Sessão inválida. Entre novamente." }, 401);

  const admin = createClient(url, serviceKey, { auth: { persistSession: false } });
  const { data: platformAdmin, error: adminError } = await admin.from("platform_admins")
    .select("user_id").eq("user_id", authData.user.id).maybeSingle();
  if (adminError || !platformAdmin) return reply({ ok: false, error: "Acesso restrito ao administrador da plataforma." }, 403);

  let body: Record<string, unknown>;
  try { body = await req.json(); } catch { return reply({ ok: false, error: "Solicitação inválida." }, 400); }
  const actorId = authData.user.id;
  const actorEmail = authData.user.email ?? null;
  const audit = async (acao: string, userId: string, metadados: Record<string, unknown>) =>
    admin.from("auditoria_plataforma").insert({
      ator_id: actorId,
      ator_email: actorEmail,
      acao,
      entidade_tipo: "usuario",
      entidade_id: userId,
      resultado: "sucesso",
      metadados_minimos: metadados,
    });

  const action = String(body.action ?? "");

  if (action === "list") {
    const { data: memberships, error } = await admin.from("empresa_membros")
      .select("empresa_id,user_id,papel_empresa,ativo,created_at").order("created_at", { ascending: false });
    if (error) return reply({ ok: false, error: "Não foi possível consultar os vínculos de usuários." }, 500);
    const { data: companies, error: companyError } = await admin.from("empresas")
      .select("id,nome_exibicao,nome_legal").order("nome_exibicao");
    if (companyError) return reply({ ok: false, error: "Não foi possível consultar as empresas." }, 500);
    const ids = [...new Set((memberships ?? []).map((m) => m.user_id))];
    const users = new Map<string, { email: string; nome: string }>();
    for (let page = 1; page <= 30 && ids.some((id) => !users.has(id)); page++) {
      const { data, error: listError } = await admin.auth.admin.listUsers({ page, perPage: 100 });
      if (listError) return reply({ ok: false, error: "Não foi possível consultar as contas." }, 500);
      for (const u of data.users) if (ids.includes(u.id)) users.set(u.id, {
        email: u.email ?? "", nome: String(u.user_metadata?.nome ?? u.user_metadata?.name ?? ""),
      });
      if (data.users.length < 100) break;
    }
    const companyMap = new Map((companies ?? []).map((c) => [c.id, c]));
    return reply({ ok: true, users: (memberships ?? []).map((m) => ({
      ...m, email: users.get(m.user_id)?.email ?? "", nome: users.get(m.user_id)?.nome ?? "",
      empresa_nome: companyMap.get(m.empresa_id)?.nome_exibicao ?? companyMap.get(m.empresa_id)?.nome_legal ?? "Empresa",
    })), companies: companies ?? [] });
  }

  if (action === "create") {
    const nome = String(body.nome ?? "").trim();
    const email = String(body.email ?? "").trim().toLowerCase();
    const password = String(body.password ?? "");
    const empresaId = String(body.empresa_id ?? "");
    const papel = String(body.papel_empresa ?? "operador");
    const allowedRoles = ["admin", "gestor", "membro"];
    if (!nome || nome.length > 120) return reply({ ok: false, error: "Informe um nome válido." }, 400);
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)) return reply({ ok: false, error: "Informe um e-mail válido." }, 400);
    if (password.length < 8 || password.length > 128) return reply({ ok: false, error: "A senha deve ter entre 8 e 128 caracteres." }, 400);
    if (!allowedRoles.includes(papel)) return reply({ ok: false, error: "Perfil inválido." }, 400);
    const { data: company, error: companyError } = await admin.from("empresas").select("id").eq("id", empresaId).maybeSingle();
    if (companyError || !company) return reply({ ok: false, error: "Empresa não encontrada." }, 404);
    const { data: created, error: createError } = await admin.auth.admin.createUser({
      email, password, email_confirm: true, user_metadata: { nome },
    });
    if (createError || !created.user) return reply({ ok: false, error: /already|registered|exists/i.test(createError?.message ?? "")
      ? "Este e-mail já possui uma conta. Não criei um usuário duplicado." : "Não foi possível criar a conta de acesso." }, 400);
    const { error: membershipError } = await admin.from("empresa_membros").insert({
      empresa_id: empresaId, user_id: created.user.id, papel_empresa: papel, ativo: true,
    });
    if (membershipError) {
      await admin.auth.admin.deleteUser(created.user.id);
      return reply({ ok: false, error: "Não foi possível vincular o usuário à empresa. A criação foi cancelada." }, 500);
    }
    const { error: auditError } = await audit("cadastrar_usuario", created.user.id, {
      email,
      nome,
      empresa_id: empresaId,
      papel_empresa: papel,
    });
    if (auditError) {
      await admin.from("empresa_membros").delete().eq("empresa_id", empresaId).eq("user_id", created.user.id);
      await admin.auth.admin.deleteUser(created.user.id);
      return reply({ ok: false, error: "Não foi possível registrar a auditoria. A criação do usuário foi cancelada." }, 500);
    }
    return reply({ ok: true }, 201);
  }

  if (action === "update") {
    const empresaId = String(body.empresa_id ?? "");
    const userId = String(body.user_id ?? "");
    const papel = body.papel_empresa === undefined ? undefined : String(body.papel_empresa);
    const ativo = typeof body.ativo === "boolean" ? body.ativo : undefined;
    if (!empresaId || !userId || (papel === undefined && ativo === undefined)) return reply({ ok: false, error: "Dados incompletos." }, 400);
    if (papel !== undefined && !["admin", "gestor", "membro"].includes(papel)) return reply({ ok: false, error: "Perfil inválido." }, 400);
    const { data: before, error: beforeError } = await admin.from("empresa_membros")
      .select("papel_empresa,ativo").eq("empresa_id", empresaId).eq("user_id", userId).maybeSingle();
    if (beforeError || !before) return reply({ ok: false, error: "Vínculo não encontrado. Confira a empresa e o usuário." }, 404);

    const patch: Record<string, unknown> = {};
    if (papel !== undefined) patch.papel_empresa = papel;
    if (ativo !== undefined) patch.ativo = ativo;
    const { data, error } = await admin.from("empresa_membros").update(patch)
      .eq("empresa_id", empresaId).eq("user_id", userId).select("user_id").maybeSingle();
    if (error || !data) return reply({ ok: false, error: "Não foi possível atualizar o vínculo. Confira a empresa e o usuário." }, 400);

    const actionName = ativo !== undefined && before.ativo !== ativo
      ? (ativo ? "reativar_usuario" : "bloquear_usuario")
      : papel !== undefined && before.papel_empresa !== papel
        ? "alterar_perfil_usuario"
        : "atualizar_vinculo_usuario";
    const { error: auditError } = await audit(actionName, userId, {
      empresa_id: empresaId,
      papel_anterior: before.papel_empresa,
      papel_novo: papel ?? before.papel_empresa,
      ativo_anterior: before.ativo,
      ativo_novo: ativo ?? before.ativo,
    });
    return reply({ ok: true, ...(auditError ? { aviso: "Alteração salva, mas não foi possível registrar a auditoria." } : {}) });
  }
  return reply({ ok: false, error: "Ação não reconhecida." }, 400);
});
