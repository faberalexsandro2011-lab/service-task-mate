-- Administrative writes for the SaaS control plane.
-- Invoked only by trusted server functions using the service_role secret.
create or replace function public.saas_admin_salvar_empresa(
  p_payload jsonb,
  p_ator_id uuid
) returns jsonb
language plpgsql
security invoker
set search_path = pg_catalog, public
as $$
declare
  v_id uuid;
begin
  if p_ator_id is distinct from 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid then
    raise exception 'Administrador da plataforma inválido.' using errcode = '42501';
  end if;
  if nullif(btrim(p_payload->>'nome_legal'), '') is null
     or nullif(btrim(p_payload->>'nome_exibicao'), '') is null
     or nullif(btrim(p_payload->>'slug'), '') is null
     or nullif(btrim(p_payload->>'email_administrativo'), '') is null then
    raise exception 'Dados obrigatórios da empresa ausentes.' using errcode = '22023';
  end if;

  insert into public.empresas (
    nome_legal, nome_exibicao, slug, documento_fiscal,
    email_administrativo, status
  ) values (
    btrim(p_payload->>'nome_legal'),
    btrim(p_payload->>'nome_exibicao'),
    lower(btrim(p_payload->>'slug')),
    nullif(btrim(p_payload->>'documento_fiscal'), ''),
    lower(btrim(p_payload->>'email_administrativo')),
    'provisionando'
  ) returning id into v_id;

  insert into public.auditoria_plataforma (
    ator_id, acao, entidade_tipo, entidade_id, resultado, metadados_minimos
  ) values (
    p_ator_id, 'cadastrar_empresa', 'empresa', v_id, 'sucesso',
    jsonb_build_object('slug', lower(btrim(p_payload->>'slug')))
  );

  return jsonb_build_object('ok', true, 'id', v_id);
end;
$$;

create or replace function public.saas_admin_salvar_plano(
  p_payload jsonb,
  p_plano_id uuid,
  p_ator_id uuid
) returns jsonb
language plpgsql
security invoker
set search_path = pg_catalog, public
as $$
declare
  v_id uuid;
begin
  if p_ator_id is distinct from 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid then
    raise exception 'Administrador da plataforma inválido.' using errcode = '42501';
  end if;
  if nullif(btrim(p_payload->>'codigo'), '') is null
     or nullif(btrim(p_payload->>'nome'), '') is null then
    raise exception 'Código e nome do plano são obrigatórios.' using errcode = '22023';
  end if;
  if coalesce((p_payload->>'limite_usuarios')::integer, 0) < 0
     or coalesce((p_payload->>'limite_unidades')::integer, 0) < 0 then
    raise exception 'Limites não podem ser negativos.' using errcode = '22023';
  end if;

  if p_plano_id is null then
    insert into public.planos (
      codigo, nome, descricao, limite_usuarios, limite_unidades, ativo
    ) values (
      lower(btrim(p_payload->>'codigo')),
      btrim(p_payload->>'nome'),
      nullif(btrim(p_payload->>'descricao'), ''),
      nullif(p_payload->>'limite_usuarios', '')::integer,
      nullif(p_payload->>'limite_unidades', '')::integer,
      coalesce((p_payload->>'ativo')::boolean, true)
    ) returning id into v_id;
  else
    update public.planos set
      codigo = lower(btrim(p_payload->>'codigo')),
      nome = btrim(p_payload->>'nome'),
      descricao = nullif(btrim(p_payload->>'descricao'), ''),
      limite_usuarios = nullif(p_payload->>'limite_usuarios', '')::integer,
      limite_unidades = nullif(p_payload->>'limite_unidades', '')::integer,
      ativo = coalesce((p_payload->>'ativo')::boolean, true),
      updated_at = now()
    where id = p_plano_id
    returning id into v_id;
    if v_id is null then
      raise exception 'Plano não encontrado.' using errcode = 'P0002';
    end if;
  end if;

  insert into public.auditoria_plataforma (
    ator_id, acao, entidade_tipo, entidade_id, resultado, metadados_minimos
  ) values (
    p_ator_id,
    case when p_plano_id is null then 'cadastrar_plano' else 'editar_plano' end,
    'plano', v_id, 'sucesso',
    jsonb_build_object('codigo', lower(btrim(p_payload->>'codigo')), 'ativo', coalesce((p_payload->>'ativo')::boolean, true))
  );

  return jsonb_build_object('ok', true, 'id', v_id);
end;
$$;

create or replace function public.saas_admin_salvar_assinatura(
  p_payload jsonb,
  p_assinatura_id uuid,
  p_ator_id uuid
) returns jsonb
language plpgsql
security invoker
set search_path = pg_catalog, public
as $$
declare
  v_id uuid;
  v_empresa_id uuid;
  v_plano_id uuid;
  v_status text;
  v_inicio timestamptz;
  v_fim timestamptz;
begin
  if p_ator_id is distinct from 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid then
    raise exception 'Administrador da plataforma inválido.' using errcode = '42501';
  end if;

  v_empresa_id := (p_payload->>'empresa_id')::uuid;
  v_plano_id := (p_payload->>'plano_id')::uuid;
  v_status := p_payload->>'status';
  v_inicio := (p_payload->>'inicio_em')::timestamptz;
  v_fim := nullif(p_payload->>'periodo_atual_fim', '')::timestamptz;

  if v_empresa_id is null or v_plano_id is null or v_inicio is null
     or v_status not in ('trial','ativa','atrasada','suspensa','cancelada','encerrada')
     or (v_fim is not null and v_fim < v_inicio) then
    raise exception 'Dados da assinatura inválidos.' using errcode = '22023';
  end if;
  if not exists (select 1 from public.empresas where id = v_empresa_id)
     or not exists (select 1 from public.planos where id = v_plano_id) then
    raise exception 'Empresa ou plano não encontrado.' using errcode = '23503';
  end if;

  if p_assinatura_id is null then
    insert into public.assinaturas (
      empresa_id, plano_id, status, inicio_em, periodo_atual_inicio,
      periodo_atual_fim, referencia_pagamento, cancelada_em
    ) values (
      v_empresa_id, v_plano_id, v_status, v_inicio, v_inicio, v_fim,
      nullif(btrim(p_payload->>'referencia_pagamento'), ''),
      case when v_status = 'cancelada' then now() else null end
    ) returning id into v_id;
  else
    update public.assinaturas set
      empresa_id = v_empresa_id,
      plano_id = v_plano_id,
      status = v_status,
      inicio_em = v_inicio,
      periodo_atual_inicio = v_inicio,
      periodo_atual_fim = v_fim,
      referencia_pagamento = nullif(btrim(p_payload->>'referencia_pagamento'), ''),
      cancelada_em = case when v_status = 'cancelada' then coalesce(cancelada_em, now()) else null end,
      updated_at = now()
    where id = p_assinatura_id
    returning id into v_id;
    if v_id is null then
      raise exception 'Assinatura não encontrada.' using errcode = 'P0002';
    end if;
  end if;

  insert into public.auditoria_plataforma (
    ator_id, acao, entidade_tipo, entidade_id, resultado, metadados_minimos
  ) values (
    p_ator_id,
    case when p_assinatura_id is null then 'cadastrar_assinatura' else 'editar_assinatura' end,
    'assinatura', v_id, 'sucesso',
    jsonb_build_object('empresa_id', v_empresa_id, 'plano_id', v_plano_id, 'status', v_status)
  );

  return jsonb_build_object('ok', true, 'id', v_id);
end;
$$;

revoke all on function public.saas_admin_salvar_empresa(jsonb, uuid) from public, anon, authenticated;
revoke all on function public.saas_admin_salvar_plano(jsonb, uuid, uuid) from public, anon, authenticated;
revoke all on function public.saas_admin_salvar_assinatura(jsonb, uuid, uuid) from public, anon, authenticated;
grant execute on function public.saas_admin_salvar_empresa(jsonb, uuid) to service_role;
grant execute on function public.saas_admin_salvar_plano(jsonb, uuid, uuid) to service_role;
grant execute on function public.saas_admin_salvar_assinatura(jsonb, uuid, uuid) to service_role;
