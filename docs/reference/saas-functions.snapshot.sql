-- REFERENCE SNAPSHOT ONLY — NOT A COMPLETE OR EXECUTABLE BASELINE.
-- Captured from Supabase SaaS TEST project nkkawojpnjdlwqmxlsto on 2026-12-08.
-- Contains definitions and effective EXECUTE grants for functions in public/private.
-- Depends on schemas/tables/roles already existing; does not include triggers,
-- RLS policies, table grants, Storage policies, or seed data.
-- Review function owners and grants in a disposable database before applying.

CREATE OR REPLACE FUNCTION private.saas_is_platform_admin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'auth'
AS $function$
  select
    (select auth.uid()) is not null
    and exists (
      select 1
      from public.platform_admins a
      where a.user_id = (select auth.uid())
    );
$function$
REVOKE ALL ON FUNCTION private.saas_is_platform_admin() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.saas_is_platform_admin() TO authenticated, service_role;

CREATE OR REPLACE FUNCTION private.saas_is_platform_admin_user(p_user_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
  select exists (select 1 from public.platform_admins a where a.user_id = p_user_id);
$function$
REVOKE ALL ON FUNCTION private.saas_is_platform_admin_user(p_user_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.saas_is_platform_admin_user(p_user_id uuid) TO authenticated, service_role;

CREATE OR REPLACE FUNCTION private.saas_user_can_create_os(p_empresa_id uuid, p_unidade_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
  SELECT private.saas_user_is_company_admin(p_empresa_id)
     OR private.saas_user_has_unit_role(p_empresa_id,p_unidade_id,ARRAY['admin_unidade','gestor','gestor_os']);
$function$
REVOKE ALL ON FUNCTION private.saas_user_can_create_os(p_empresa_id uuid, p_unidade_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.saas_user_can_create_os(p_empresa_id uuid, p_unidade_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION private.saas_user_can_manage_company(p_empresa_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
  SELECT EXISTS (
    SELECT 1 FROM public.empresa_membros em
    WHERE em.empresa_id=p_empresa_id
      AND em.user_id=(SELECT auth.uid())
      AND em.ativo=true
      AND em.papel_empresa IN ('proprietario','admin','gestor')
  );
$function$
REVOKE ALL ON FUNCTION private.saas_user_can_manage_company(p_empresa_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.saas_user_can_manage_company(p_empresa_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION private.saas_user_can_manage_fleet(p_empresa_id uuid, p_unidade_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
  SELECT private.saas_user_is_company_admin(p_empresa_id)
     OR private.saas_user_has_unit_role(p_empresa_id,p_unidade_id,ARRAY['admin_unidade','gestor','tecnico']);
$function$
REVOKE ALL ON FUNCTION private.saas_user_can_manage_fleet(p_empresa_id uuid, p_unidade_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.saas_user_can_manage_fleet(p_empresa_id uuid, p_unidade_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION private.saas_user_can_manage_stock(p_empresa_id uuid, p_unidade_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
  SELECT private.saas_user_is_company_admin(p_empresa_id)
     OR private.saas_user_has_unit_role(p_empresa_id,p_unidade_id,ARRAY['admin_unidade','gestor']);
$function$
REVOKE ALL ON FUNCTION private.saas_user_can_manage_stock(p_empresa_id uuid, p_unidade_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.saas_user_can_manage_stock(p_empresa_id uuid, p_unidade_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION private.saas_user_can_manage_unit(p_empresa_id uuid, p_unidade_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
  SELECT private.saas_user_is_company_admin(p_empresa_id)
     OR private.saas_user_has_unit_role(p_empresa_id,p_unidade_id,ARRAY['admin_unidade','gestor']);
$function$
REVOKE ALL ON FUNCTION private.saas_user_can_manage_unit(p_empresa_id uuid, p_unidade_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.saas_user_can_manage_unit(p_empresa_id uuid, p_unidade_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION private.saas_user_can_read_os(p_empresa_id uuid, p_unidade_id uuid, p_tecnico_id uuid, p_tecnico_email text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
  SELECT private.saas_user_is_company_member(p_empresa_id)
     AND (
       EXISTS (
         SELECT 1 FROM public.empresa_membros em
         WHERE em.empresa_id = p_empresa_id
           AND em.user_id = (SELECT auth.uid())
           AND em.ativo = true
           AND em.papel_empresa IN ('proprietario','admin','gestor')
       )
       OR private.saas_user_has_unit_role(
         p_empresa_id,p_unidade_id,
         ARRAY['admin_unidade','gestor','gestor_os','tecnico','visualizador']
       )
       OR (
         private.saas_user_has_unit_role(p_empresa_id,p_unidade_id,ARRAY['tecnico'])
         AND (
           p_tecnico_id = (SELECT auth.uid())
           OR lower(coalesce(p_tecnico_email,'')) =
              lower(coalesce((SELECT auth.jwt())->>'email',''))
         )
       )
     );
$function$
REVOKE ALL ON FUNCTION private.saas_user_can_read_os(p_empresa_id uuid, p_unidade_id uuid, p_tecnico_id uuid, p_tecnico_email text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.saas_user_can_read_os(p_empresa_id uuid, p_unidade_id uuid, p_tecnico_id uuid, p_tecnico_email text) TO authenticated;

CREATE OR REPLACE FUNCTION private.saas_user_can_read_unit(p_empresa_id uuid, p_unidade_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
  SELECT private.saas_user_is_company_member(p_empresa_id)
     AND (
       EXISTS (
         SELECT 1 FROM public.empresa_membros em
         WHERE em.empresa_id=p_empresa_id
           AND em.user_id=(SELECT auth.uid())
           AND em.ativo=true
           AND em.papel_empresa IN ('proprietario','admin','gestor')
       )
       OR private.saas_user_has_unit_role(
         p_empresa_id,p_unidade_id,
         ARRAY['admin_unidade','gestor','gestor_os','tecnico','visualizador']
       )
     );
$function$
REVOKE ALL ON FUNCTION private.saas_user_can_read_unit(p_empresa_id uuid, p_unidade_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.saas_user_can_read_unit(p_empresa_id uuid, p_unidade_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION private.saas_user_can_transfer_fleet(p_empresa_id uuid, p_unidade_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
  SELECT private.saas_user_is_company_admin(p_empresa_id)
     OR EXISTS (
       SELECT 1 FROM public.empresa_membros em
       WHERE em.empresa_id=p_empresa_id
         AND em.user_id=(SELECT auth.uid())
         AND em.ativo=true
         AND em.papel_empresa='gestor'
     )
     OR private.saas_user_has_unit_role(p_empresa_id,p_unidade_id,ARRAY['admin_unidade','gestor']);
$function$
REVOKE ALL ON FUNCTION private.saas_user_can_transfer_fleet(p_empresa_id uuid, p_unidade_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.saas_user_can_transfer_fleet(p_empresa_id uuid, p_unidade_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION private.saas_user_has_unit_role(p_empresa_id uuid, p_unidade_id uuid, p_roles text[])
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
  SELECT (SELECT auth.uid()) IS NOT NULL
     AND private.saas_user_is_company_member(p_empresa_id)
     AND EXISTS (
       SELECT 1 FROM public.usuarios_unidades uu
       WHERE uu.empresa_id = p_empresa_id
         AND uu.unidade_id = p_unidade_id
         AND uu.user_id = (SELECT auth.uid())
         AND uu.ativo = true
         AND uu.perfil = ANY(p_roles)
     );
$function$
REVOKE ALL ON FUNCTION private.saas_user_has_unit_role(p_empresa_id uuid, p_unidade_id uuid, p_roles text[]) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.saas_user_has_unit_role(p_empresa_id uuid, p_unidade_id uuid, p_roles text[]) TO authenticated;

CREATE OR REPLACE FUNCTION private.saas_user_is_company_admin(p_empresa_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
  SELECT (SELECT auth.uid()) IS NOT NULL
     AND EXISTS (
       SELECT 1
       FROM public.empresa_membros em
       WHERE em.empresa_id = p_empresa_id
         AND em.user_id = (SELECT auth.uid())
         AND em.ativo = true
         AND em.papel_empresa IN ('proprietario', 'admin')
     );
$function$
REVOKE ALL ON FUNCTION private.saas_user_is_company_admin(p_empresa_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.saas_user_is_company_admin(p_empresa_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION private.saas_user_is_company_member(p_empresa_id uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
  SELECT (SELECT auth.uid()) IS NOT NULL
     AND EXISTS (
       SELECT 1
       FROM public.empresa_membros em
       WHERE em.empresa_id = p_empresa_id
         AND em.user_id = (SELECT auth.uid())
         AND em.ativo = true
     );
$function$
REVOKE ALL ON FUNCTION private.saas_user_is_company_member(p_empresa_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.saas_user_is_company_member(p_empresa_id uuid) TO authenticated;

CREATE OR REPLACE FUNCTION public.is_platform_admin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'auth'
AS $function$
  select exists (
    select 1
    from public.platform_admins pa
    where pa.user_id = auth.uid()
  );
$function$
REVOKE ALL ON FUNCTION public.is_platform_admin() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.is_platform_admin() TO authenticated, service_role;

CREATE OR REPLACE FUNCTION public.registrar_dispositivo_acesso(p_device_id text, p_nome_dispositivo text DEFAULT NULL::text, p_user_agent text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'auth'
AS $function$
DECLARE
  v_user_id uuid := auth.uid();
  v_email text := auth.jwt() ->> 'email';
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'É necessário entrar na conta.';
  END IF;

  IF p_device_id IS NULL OR length(trim(p_device_id)) < 16 OR length(p_device_id) > 128 THEN
    RAISE EXCEPTION 'Identificador de dispositivo inválido.';
  END IF;

  -- Platform administrators are not company members. Their device is
  -- still protected by the exclusive-session RPC below.
  IF EXISTS (SELECT 1 FROM public.platform_admins pa WHERE pa.user_id = v_user_id) THEN
    RETURN jsonb_build_object('permitido', true);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM public.empresa_membros em
    WHERE em.user_id = v_user_id AND em.ativo = true
  ) THEN
    RETURN jsonb_build_object(
      'permitido', false,
      'motivo', 'Sua conta ainda não está vinculada a uma empresa ativa.'
    );
  END IF;

  IF EXISTS (
    SELECT 1
    FROM public.dispositivos_acesso da
    JOIN public.empresa_membros em
      ON em.empresa_id = da.empresa_id AND em.user_id = da.user_id AND em.ativo = true
    WHERE da.user_id = v_user_id
      AND da.device_id = p_device_id
      AND da.bloqueado = true
  ) THEN
    RETURN jsonb_build_object(
      'permitido', false,
      'motivo', 'Este dispositivo foi bloqueado pelo gestor geral.'
    );
  END IF;

  INSERT INTO public.dispositivos_acesso (
    empresa_id, user_id, user_email, device_id, nome_dispositivo,
    user_agent, ultimo_acesso_em
  )
  SELECT
    em.empresa_id,
    v_user_id,
    v_email,
    p_device_id,
    coalesce(nullif(trim(p_nome_dispositivo), ''), 'Dispositivo sem nome'),
    left(coalesce(p_user_agent, ''), 1000),
    now()
  FROM public.empresa_membros em
  WHERE em.user_id = v_user_id AND em.ativo = true
  ON CONFLICT (empresa_id, user_id, device_id) DO UPDATE
    SET user_email = EXCLUDED.user_email,
        nome_dispositivo = CASE
          WHEN public.dispositivos_acesso.nome_dispositivo = 'Dispositivo sem nome'
            THEN EXCLUDED.nome_dispositivo
          ELSE public.dispositivos_acesso.nome_dispositivo
        END,
        user_agent = left(coalesce(nullif(EXCLUDED.user_agent, ''), public.dispositivos_acesso.user_agent, ''), 1000),
        ultimo_acesso_em = now();

  RETURN jsonb_build_object('permitido', true);
END;
$function$
REVOKE ALL ON FUNCTION public.registrar_dispositivo_acesso(p_device_id text, p_nome_dispositivo text, p_user_agent text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.registrar_dispositivo_acesso(p_device_id text, p_nome_dispositivo text, p_user_agent text) TO authenticated, service_role;

CREATE OR REPLACE FUNCTION public.registrar_sessao_dispositivo(p_device_id text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'auth'
AS $function$
DECLARE
  v_user_id uuid := auth.uid();
BEGIN
  IF v_user_id IS NULL THEN
    RAISE EXCEPTION 'É necessário entrar na conta.';
  END IF;

  IF p_device_id IS NULL OR length(trim(p_device_id)) < 16 OR length(p_device_id) > 128 THEN
    RAISE EXCEPTION 'Identificador de dispositivo inválido.';
  END IF;

  IF EXISTS (SELECT 1 FROM public.platform_admins pa WHERE pa.user_id = v_user_id) THEN
    INSERT INTO public.platform_admin_sessoes_dispositivo (user_id, device_id, atualizado_em)
    VALUES (v_user_id, p_device_id, now())
    ON CONFLICT (user_id) DO UPDATE
      SET device_id = EXCLUDED.device_id, atualizado_em = now();
    RETURN jsonb_build_object('permitido', true);
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM public.empresa_membros em
    WHERE em.user_id = v_user_id AND em.ativo = true
  ) THEN
    RAISE EXCEPTION 'Sua conta não está vinculada a uma empresa ativa.';
  END IF;

  INSERT INTO public.sessoes_dispositivo_ativas (empresa_id, user_id, device_id, atualizado_em)
  SELECT em.empresa_id, v_user_id, p_device_id, now()
  FROM public.empresa_membros em
  WHERE em.user_id = v_user_id AND em.ativo = true
  ON CONFLICT (empresa_id, user_id) DO UPDATE
    SET device_id = EXCLUDED.device_id, atualizado_em = now();

  RETURN jsonb_build_object('permitido', true);
END;
$function$
REVOKE ALL ON FUNCTION public.registrar_sessao_dispositivo(p_device_id text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.registrar_sessao_dispositivo(p_device_id text) TO authenticated, service_role;

CREATE OR REPLACE FUNCTION public.saas_admin_salvar_assinatura(p_payload jsonb, p_assinatura_id uuid, p_ator_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public'
AS $function$
declare v_id uuid; v_empresa_id uuid; v_plano_id uuid; v_status text; v_inicio timestamptz; v_fim timestamptz;
begin
  if not private.saas_is_platform_admin_user(p_ator_id) then
    raise exception 'Administrador da plataforma inválido.' using errcode='42501';
  end if;
  v_empresa_id := (p_payload->>'empresa_id')::uuid;
  v_plano_id := (p_payload->>'plano_id')::uuid;
  v_status := p_payload->>'status';
  v_inicio := (p_payload->>'inicio_em')::timestamptz;
  v_fim := nullif(p_payload->>'periodo_atual_fim','')::timestamptz;
  if v_empresa_id is null or v_plano_id is null or v_inicio is null
    or v_status not in ('trial','ativa','atrasada','suspensa','cancelada','encerrada')
    or (v_fim is not null and v_fim < v_inicio) then
    raise exception 'Dados da assinatura inválidos.' using errcode='22023';
  end if;
  if not exists(select 1 from public.empresas where id=v_empresa_id)
     or not exists(select 1 from public.planos where id=v_plano_id) then
    raise exception 'Empresa ou plano não encontrado.' using errcode='23503';
  end if;
  if p_assinatura_id is null then
    insert into public.assinaturas(empresa_id,plano_id,status,inicio_em,periodo_atual_inicio,
      periodo_atual_fim,referencia_pagamento,cancelada_em)
    values(v_empresa_id,v_plano_id,v_status,v_inicio,v_inicio,v_fim,
      nullif(btrim(p_payload->>'referencia_pagamento'),''),
      case when v_status='cancelada' then now() else null end)
    returning id into v_id;
  else
    update public.assinaturas set empresa_id=v_empresa_id,plano_id=v_plano_id,status=v_status,
      inicio_em=v_inicio,periodo_atual_inicio=v_inicio,periodo_atual_fim=v_fim,
      referencia_pagamento=nullif(btrim(p_payload->>'referencia_pagamento'),''),
      cancelada_em=case when v_status='cancelada' then coalesce(cancelada_em,now()) else null end,
      updated_at=now()
    where id=p_assinatura_id returning id into v_id;
    if v_id is null then raise exception 'Assinatura não encontrada.' using errcode='P0002'; end if;
  end if;
  insert into public.auditoria_plataforma(ator_id,acao,entidade_tipo,entidade_id,resultado,metadados_minimos)
  values(p_ator_id,case when p_assinatura_id is null then 'cadastrar_assinatura' else 'editar_assinatura' end,
    'assinatura',v_id,'sucesso',jsonb_build_object('empresa_id',v_empresa_id,'plano_id',v_plano_id,'status',v_status));
  return jsonb_build_object('ok',true,'id',v_id);
end;
$function$
REVOKE ALL ON FUNCTION public.saas_admin_salvar_assinatura(p_payload jsonb, p_assinatura_id uuid, p_ator_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.saas_admin_salvar_assinatura(p_payload jsonb, p_assinatura_id uuid, p_ator_id uuid) TO service_role;

CREATE OR REPLACE FUNCTION public.saas_admin_salvar_empresa(p_payload jsonb, p_ator_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public'
AS $function$
declare
  v_id uuid;
begin
  if auth.uid() is null or p_ator_id is distinct from auth.uid() then
    raise exception 'Sessão do administrador inválida.' using errcode = '42501';
  end if;
  if not private.saas_is_platform_admin_user(auth.uid()) then
    raise exception 'Administrador da plataforma inválido.' using errcode = '42501';
  end if;
  if nullif(btrim(p_payload->>'nome_legal'), '') is null
     or nullif(btrim(p_payload->>'nome_exibicao'), '') is null
     or nullif(btrim(p_payload->>'slug'), '') is null
     or nullif(btrim(p_payload->>'email_administrativo'), '') is null then
    raise exception 'Dados obrigatórios da empresa ausentes.' using errcode = '22023';
  end if;
  insert into public.empresas (nome_legal,nome_exibicao,slug,documento_fiscal,email_administrativo,status)
  values (btrim(p_payload->>'nome_legal'),btrim(p_payload->>'nome_exibicao'),
    lower(btrim(p_payload->>'slug')),nullif(btrim(p_payload->>'documento_fiscal'),''),
    lower(btrim(p_payload->>'email_administrativo')),'provisionando')
  returning id into v_id;
  insert into public.auditoria_plataforma (ator_id,acao,entidade_tipo,entidade_id,resultado,metadados_minimos)
  values (auth.uid(),'cadastrar_empresa','empresa',v_id,'sucesso',
    jsonb_build_object('slug',lower(btrim(p_payload->>'slug'))));
  return jsonb_build_object('ok',true,'id',v_id);
end;
$function$
REVOKE ALL ON FUNCTION public.saas_admin_salvar_empresa(p_payload jsonb, p_ator_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.saas_admin_salvar_empresa(p_payload jsonb, p_ator_id uuid) TO authenticated, service_role;

CREATE OR REPLACE FUNCTION public.saas_admin_salvar_plano(p_payload jsonb, p_plano_id uuid, p_ator_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public'
AS $function$
declare v_id uuid;
begin
  if not private.saas_is_platform_admin_user(p_ator_id) then
    raise exception 'Administrador da plataforma inválido.' using errcode = '42501';
  end if;
  if nullif(btrim(p_payload->>'codigo'),'') is null or nullif(btrim(p_payload->>'nome'),'') is null then
    raise exception 'Código e nome do plano são obrigatórios.' using errcode = '22023';
  end if;
  if coalesce((p_payload->>'limite_usuarios')::integer,0) < 0
     or coalesce((p_payload->>'limite_unidades')::integer,0) < 0 then
    raise exception 'Limites não podem ser negativos.' using errcode = '22023';
  end if;
  if p_plano_id is null then
    insert into public.planos(codigo,nome,descricao,limite_usuarios,limite_unidades,ativo)
    values(lower(btrim(p_payload->>'codigo')),btrim(p_payload->>'nome'),
      nullif(btrim(p_payload->>'descricao'),''),nullif(p_payload->>'limite_usuarios','')::integer,
      nullif(p_payload->>'limite_unidades','')::integer,coalesce((p_payload->>'ativo')::boolean,true))
    returning id into v_id;
  else
    update public.planos set codigo=lower(btrim(p_payload->>'codigo')),nome=btrim(p_payload->>'nome'),
      descricao=nullif(btrim(p_payload->>'descricao'),''),limite_usuarios=nullif(p_payload->>'limite_usuarios','')::integer,
      limite_unidades=nullif(p_payload->>'limite_unidades','')::integer,
      ativo=coalesce((p_payload->>'ativo')::boolean,true),updated_at=now()
    where id=p_plano_id returning id into v_id;
    if v_id is null then raise exception 'Plano não encontrado.' using errcode='P0002'; end if;
  end if;
  insert into public.auditoria_plataforma(ator_id,acao,entidade_tipo,entidade_id,resultado,metadados_minimos)
  values(p_ator_id,case when p_plano_id is null then 'cadastrar_plano' else 'editar_plano' end,
    'plano',v_id,'sucesso',jsonb_build_object('codigo',lower(btrim(p_payload->>'codigo')),
    'ativo',coalesce((p_payload->>'ativo')::boolean,true)));
  return jsonb_build_object('ok',true,'id',v_id);
end;
$function$
REVOKE ALL ON FUNCTION public.saas_admin_salvar_plano(p_payload jsonb, p_plano_id uuid, p_ator_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.saas_admin_salvar_plano(p_payload jsonb, p_plano_id uuid, p_ator_id uuid) TO service_role;

CREATE OR REPLACE FUNCTION public.saas_admin_vincular_membro_empresa(p_empresa_id uuid, p_user_id uuid, p_papel_empresa text, p_ator_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public'
AS $function$
DECLARE
  v_ativo boolean;
BEGIN
  IF p_ator_id IS NULL OR NOT private.saas_is_platform_admin_user(p_ator_id) THEN
    RAISE EXCEPTION 'Administrador da plataforma inválido.' USING errcode = '42501';
  END IF;

  IF p_empresa_id IS NULL OR p_user_id IS NULL
     OR p_papel_empresa NOT IN ('proprietario', 'admin', 'gestor', 'membro') THEN
    RAISE EXCEPTION 'Dados do vínculo inválidos.' USING errcode = '22023';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.empresas e WHERE e.id = p_empresa_id) THEN
    RAISE EXCEPTION 'Empresa não encontrada.' USING errcode = '23503';
  END IF;

  INSERT INTO public.empresa_membros (empresa_id, user_id, papel_empresa, ativo)
  VALUES (p_empresa_id, p_user_id, p_papel_empresa, true)
  ON CONFLICT (empresa_id, user_id)
  DO UPDATE SET
    papel_empresa = EXCLUDED.papel_empresa,
    ativo = true,
    updated_at = now();

  INSERT INTO public.auditoria_plataforma
    (ator_id, acao, entidade_tipo, entidade_id, resultado, metadados_minimos)
  VALUES
    (p_ator_id, 'vincular_membro_empresa', 'empresa_membro', p_user_id,
     'sucesso', jsonb_build_object(
       'empresa_id', p_empresa_id,
       'papel_empresa', p_papel_empresa
     ));

  SELECT em.ativo INTO v_ativo
  FROM public.empresa_membros em
  WHERE em.empresa_id = p_empresa_id AND em.user_id = p_user_id;

  RETURN jsonb_build_object(
    'ok', true,
    'empresa_id', p_empresa_id,
    'user_id', p_user_id,
    'papel_empresa', p_papel_empresa,
    'ativo', v_ativo
  );
END;
$function$
REVOKE ALL ON FUNCTION public.saas_admin_vincular_membro_empresa(p_empresa_id uuid, p_user_id uuid, p_papel_empresa text, p_ator_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.saas_admin_vincular_membro_empresa(p_empresa_id uuid, p_user_id uuid, p_papel_empresa text, p_ator_id uuid) TO service_role;

CREATE OR REPLACE FUNCTION public.saas_auditar_mutacao_plataforma()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare
  v_actor uuid := auth.uid();
  v_action text;
  v_entity_id uuid;
  v_metadata jsonb := '{}'::jsonb;
begin
  if v_actor is null then
    return case when tg_op = 'DELETE' then old else new end;
  end if;

  v_entity_id := (case when tg_op = 'DELETE' then to_jsonb(old) else to_jsonb(new) end)->>'id';

  if tg_table_name = 'empresas' then
    v_action := 'atualizar_empresa';
    v_metadata := jsonb_build_object(
      'slug', new.slug,
      'status_anterior', old.status,
      'status_novo', new.status
    );
  elsif tg_table_name = 'planos' then
    if tg_op = 'INSERT' then
      v_action := 'cadastrar_plano';
      v_metadata := jsonb_build_object('codigo', new.codigo, 'nome', new.nome, 'ativo', new.ativo);
    else
      v_action := case when old.ativo is distinct from new.ativo then 'alterar_status_plano' else 'atualizar_plano' end;
      v_metadata := jsonb_build_object(
        'codigo', new.codigo,
        'nome', new.nome,
        'ativo_anterior', old.ativo,
        'ativo_novo', new.ativo
      );
    end if;
  elsif tg_table_name = 'assinaturas' then
    if tg_op = 'INSERT' then
      v_action := 'criar_assinatura';
      v_metadata := jsonb_build_object('empresa_id', new.empresa_id, 'plano_id', new.plano_id, 'status', new.status);
    else
      v_action := case
        when old.status is distinct from new.status then 'alterar_status_assinatura'
        when old.periodo_atual_inicio is distinct from new.periodo_atual_inicio
          or old.periodo_atual_fim is distinct from new.periodo_atual_fim then 'alterar_periodo_assinatura'
        else 'atualizar_assinatura'
      end;
      v_metadata := jsonb_build_object(
        'empresa_id', new.empresa_id,
        'plano_id', new.plano_id,
        'status_anterior', old.status,
        'status_novo', new.status,
        'periodo_inicio', new.periodo_atual_inicio,
        'periodo_fim', new.periodo_atual_fim
      );
    end if;
  else
    return case when tg_op = 'DELETE' then old else new end;
  end if;

  insert into public.auditoria_plataforma
    (ator_id, acao, entidade_tipo, entidade_id, resultado, metadados_minimos)
  values
    (v_actor, v_action,
     case when tg_table_name = 'empresas' then 'empresa'
          when tg_table_name = 'planos' then 'plano'
          else 'assinatura' end,
     v_entity_id, 'sucesso', v_metadata);

  return case when tg_op = 'DELETE' then old else new end;
end;
$function$
REVOKE ALL ON FUNCTION public.saas_auditar_mutacao_plataforma() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.saas_auditar_mutacao_plataforma() TO service_role;

CREATE OR REPLACE FUNCTION public.saas_auditoria_preencher_email_ator()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if new.ator_email is null and new.ator_id is not null then
    select u.email into new.ator_email
    from auth.users u
    where u.id = new.ator_id;
  end if;
  return new;
end;
$function$
REVOKE ALL ON FUNCTION public.saas_auditoria_preencher_email_ator() FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION public.saas_bloquear_mutacao_auditoria()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'pg_catalog', 'public'
AS $function$
begin
  raise exception 'A auditoria da plataforma é somente de acréscimo.' using errcode = '55000';
end;
$function$
REVOKE ALL ON FUNCTION public.saas_bloquear_mutacao_auditoria() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.saas_bloquear_mutacao_auditoria() TO service_role;

CREATE OR REPLACE FUNCTION public.saas_revisar_provisionamento_atomico(p_event_id uuid, p_decisao text, p_ator_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
declare v_event public.eventos_provisionamento%rowtype; v_empresa public.empresas%rowtype;
  v_next_status text; v_message text;
begin
  if not private.saas_is_platform_admin_user(p_ator_id) then
    raise exception 'Administrador da plataforma inválido.' using errcode='42501';
  end if;
  if p_decisao not in ('aprovar','rejeitar') then raise exception 'Decisão inválida.' using errcode='22023'; end if;
  select * into v_event from public.eventos_provisionamento where id=p_event_id for update;
  if not found then raise exception 'Solicitação não encontrada.' using errcode='P0002'; end if;
  if v_event.tipo<>'solicitacao_manual_assistida' or v_event.status<>'iniciado' then
    raise exception 'Solicitação já analisada ou incompatível com este fluxo.' using errcode='23514';
  end if;
  if p_decisao='aprovar' then
    select * into v_empresa from public.empresas where id=v_event.empresa_id for update;
    if not found or v_empresa.status in ('suspensa','encerrada') then
      raise exception 'Empresa suspensa, encerrada ou indisponível.' using errcode='23514';
    end if;
    if not exists(select 1 from public.assinaturas a join public.planos p on p.id=a.plano_id
      where a.empresa_id=v_event.empresa_id and a.status in ('trial','ativa') and p.ativo is true) then
      raise exception 'Aprovação exige assinatura trial/ativa e plano ativo.' using errcode='23514';
    end if;
    v_next_status:='aprovado';
    v_message:='Solicitação validada pelo administrador. Nenhum projeto foi criado.';
  else
    v_next_status:='rejeitado';
    v_message:='Solicitação rejeitada pelo administrador. Nenhum projeto foi criado.';
  end if;
  update public.eventos_provisionamento set status=v_next_status,mensagem_segura=v_message,finalizado_em=now()
    where id=p_event_id;
  insert into public.auditoria_plataforma(ator_id,acao,entidade_tipo,entidade_id,resultado,metadados_minimos)
  values(p_ator_id,case when p_decisao='aprovar' then 'aprovar_solicitacao_provisionamento'
    else 'rejeitar_solicitacao_provisionamento' end,'evento_provisionamento',p_event_id,'sucesso',
    jsonb_build_object('empresa_id',v_event.empresa_id,'status',v_next_status,'projeto_criado',false));
  return jsonb_build_object('ok',true,'status',v_next_status,'event_id',p_event_id,'empresa_id',v_event.empresa_id);
end;
$function$
REVOKE ALL ON FUNCTION public.saas_revisar_provisionamento_atomico(p_event_id uuid, p_decisao text, p_ator_id uuid) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.saas_revisar_provisionamento_atomico(p_event_id uuid, p_decisao text, p_ator_id uuid) TO service_role;

CREATE OR REPLACE FUNCTION public.saas_solicitar_provisionamento_atomico(p_empresa_id uuid, p_ator_id uuid, p_idempotency_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
declare v_empresa public.empresas%rowtype; v_event public.eventos_provisionamento%rowtype;
begin
  if not private.saas_is_platform_admin_user(p_ator_id) then
    raise exception 'Administrador da plataforma inválido.' using errcode='42501';
  end if;
  if p_empresa_id is null or p_idempotency_key is distinct from ('tenant-provisioning:'||p_empresa_id::text||':request-v1') then
    raise exception 'Identificador de solicitação inválido.' using errcode='22023';
  end if;
  select * into v_event from public.eventos_provisionamento where idempotency_key=p_idempotency_key;
  if found then return jsonb_build_object('ok',true,'repeated',true,'event_id',v_event.id,'status',v_event.status); end if;
  select * into v_empresa from public.empresas where id=p_empresa_id for update;
  if not found then raise exception 'Empresa não encontrada.' using errcode='P0002'; end if;
  if v_empresa.status in ('suspensa','encerrada') then
    raise exception 'Empresa suspensa ou encerrada não pode iniciar provisionamento.' using errcode='23514';
  end if;
  if not exists(select 1 from public.assinaturas a join public.planos p on p.id=a.plano_id
    where a.empresa_id=p_empresa_id and a.status in ('trial','ativa') and p.ativo is true) then
    raise exception 'Empresa sem assinatura trial/ativa vinculada a plano ativo.' using errcode='23514';
  end if;
  insert into public.eventos_provisionamento(empresa_id,tipo,status,idempotency_key,tentativa,mensagem_segura)
  values(p_empresa_id,'solicitacao_manual_assistida','iniciado',p_idempotency_key,1,
    'Solicitação registrada. A criação do projeto está desativada nesta etapa.')
  on conflict(idempotency_key) do nothing returning * into v_event;
  if v_event.id is null then
    select * into v_event from public.eventos_provisionamento where idempotency_key=p_idempotency_key;
    return jsonb_build_object('ok',true,'repeated',true,'event_id',v_event.id,'status',v_event.status);
  end if;
  insert into public.auditoria_plataforma(ator_id,acao,entidade_tipo,entidade_id,resultado,metadados_minimos)
  values(p_ator_id,'solicitar_provisionamento','empresa',p_empresa_id,'sucesso',
    jsonb_build_object('evento_id',v_event.id,'modo','manual_assistido_sem_criacao_de_projeto'));
  return jsonb_build_object('ok',true,'repeated',false,'event_id',v_event.id,'status',v_event.status);
end;
$function$
REVOKE ALL ON FUNCTION public.saas_solicitar_provisionamento_atomico(p_empresa_id uuid, p_ator_id uuid, p_idempotency_key text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.saas_solicitar_provisionamento_atomico(p_empresa_id uuid, p_ator_id uuid, p_idempotency_key text) TO service_role;

CREATE OR REPLACE FUNCTION public.set_provisioning_event_actor()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public', 'auth'
AS $function$
declare
  v_user auth.users%rowtype;
begin
  if new.ator_id is null then
    new.ator_id := auth.uid();
  end if;
  if new.ator_nome is null or btrim(new.ator_nome) = '' then
    if new.ator_id is not null then
      select * into v_user from auth.users where id = new.ator_id;
      new.ator_nome := coalesce(
        nullif(btrim(v_user.raw_user_meta_data ->> 'full_name'), ''),
        nullif(btrim(v_user.raw_user_meta_data ->> 'name'), ''),
        nullif(btrim(v_user.raw_user_meta_data ->> 'display_name'), ''),
        nullif(btrim(v_user.email), ''),
        'Administrador'
      );
    else
      new.ator_nome := 'Administrador';
    end if;
  end if;
  return new;
end;
$function$
REVOKE ALL ON FUNCTION public.set_provisioning_event_actor() FROM PUBLIC, anon, authenticated, service_role;


CREATE OR REPLACE FUNCTION public.verificar_sessao_dispositivo(p_device_id text)
 RETURNS boolean
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public', 'auth'
AS $function$
DECLARE
  v_user_id uuid := auth.uid();
BEGIN
  IF v_user_id IS NULL OR p_device_id IS NULL THEN
    RETURN false;
  END IF;

  IF EXISTS (SELECT 1 FROM public.platform_admins pa WHERE pa.user_id = v_user_id) THEN
    RETURN EXISTS (
      SELECT 1 FROM public.platform_admin_sessoes_dispositivo s
      WHERE s.user_id = v_user_id AND s.device_id = p_device_id
    );
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM public.empresa_membros em
    WHERE em.user_id = v_user_id AND em.ativo = true
  ) THEN
    RETURN false;
  END IF;

  RETURN NOT EXISTS (
    SELECT 1
    FROM public.empresa_membros em
    WHERE em.user_id = v_user_id AND em.ativo = true
      AND NOT EXISTS (
        SELECT 1
        FROM public.sessoes_dispositivo_ativas s
        WHERE s.empresa_id = em.empresa_id
          AND s.user_id = v_user_id
          AND s.device_id = p_device_id
      )
  );
END;
$function$
REVOKE ALL ON FUNCTION public.verificar_sessao_dispositivo(p_device_id text) FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.verificar_sessao_dispositivo(p_device_id text) TO authenticated, service_role;
