-- SaaS control-plane security, atomic provisioning, and append-only audit.
-- Applied to the dedicated CM_TRANSPORTE control project.

-- Require the platform administrator identity and MFA AAL2 for browser-accessible
-- management of companies, plans, and subscriptions.
drop policy if exists saas_admin_insert_empresas on public.empresas;
drop policy if exists saas_admin_select_empresas on public.empresas;
drop policy if exists saas_admin_update_empresas on public.empresas;
create policy saas_admin_select_empresas on public.empresas
  for select to authenticated
  using ((select auth.uid()) = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid
     and (select auth.jwt() ->> 'aal') = 'aal2');
create policy saas_admin_insert_empresas on public.empresas
  for insert to authenticated
  with check ((select auth.uid()) = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid
          and (select auth.jwt() ->> 'aal') = 'aal2');
create policy saas_admin_update_empresas on public.empresas
  for update to authenticated
  using ((select auth.uid()) = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid
     and (select auth.jwt() ->> 'aal') = 'aal2')
  with check ((select auth.uid()) = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid
          and (select auth.jwt() ->> 'aal') = 'aal2');

drop policy if exists saas_admin_insert_planos on public.planos;
drop policy if exists saas_admin_select_planos on public.planos;
drop policy if exists saas_admin_update_planos on public.planos;
create policy saas_admin_select_planos on public.planos
  for select to authenticated
  using ((select auth.uid()) = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid
     and (select auth.jwt() ->> 'aal') = 'aal2');
create policy saas_admin_insert_planos on public.planos
  for insert to authenticated
  with check ((select auth.uid()) = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid
          and (select auth.jwt() ->> 'aal') = 'aal2');
create policy saas_admin_update_planos on public.planos
  for update to authenticated
  using ((select auth.uid()) = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid
     and (select auth.jwt() ->> 'aal') = 'aal2')
  with check ((select auth.uid()) = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid
          and (select auth.jwt() ->> 'aal') = 'aal2');

drop policy if exists saas_admin_insert_assinaturas on public.assinaturas;
drop policy if exists saas_admin_select_assinaturas on public.assinaturas;
drop policy if exists saas_admin_update_assinaturas on public.assinaturas;
create policy saas_admin_select_assinaturas on public.assinaturas
  for select to authenticated
  using ((select auth.uid()) = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid
     and (select auth.jwt() ->> 'aal') = 'aal2');
create policy saas_admin_insert_assinaturas on public.assinaturas
  for insert to authenticated
  with check ((select auth.uid()) = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid
          and (select auth.jwt() ->> 'aal') = 'aal2');
create policy saas_admin_update_assinaturas on public.assinaturas
  for update to authenticated
  using ((select auth.uid()) = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid
     and (select auth.jwt() ->> 'aal') = 'aal2')
  with check ((select auth.uid()) = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid
          and (select auth.jwt() ->> 'aal') = 'aal2');

-- Enforce at most one trial/active subscription per company.
create unique index if not exists ux_assinaturas_empresa_trial_ativa
  on public.assinaturas (empresa_id)
  where status in ('trial', 'ativa');

-- Request creation and its audit record are committed or rolled back together.
create or replace function public.saas_solicitar_provisionamento_atomico(
  p_empresa_id uuid,
  p_ator_id uuid,
  p_idempotency_key text
) returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_empresa public.empresas%rowtype;
  v_event public.eventos_provisionamento%rowtype;
begin
  if p_ator_id is distinct from 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid then
    raise exception 'Administrador da plataforma inválido.' using errcode = '42501';
  end if;
  if p_empresa_id is null or p_idempotency_key is distinct from
     ('tenant-provisioning:' || p_empresa_id::text || ':request-v1') then
    raise exception 'Identificador de solicitação inválido.' using errcode = '22023';
  end if;

  select * into v_event
  from public.eventos_provisionamento
  where idempotency_key = p_idempotency_key;
  if found then
    return jsonb_build_object('ok', true, 'repeated', true,
      'event_id', v_event.id, 'status', v_event.status);
  end if;

  select * into v_empresa
  from public.empresas
  where id = p_empresa_id
  for update;
  if not found then
    raise exception 'Empresa não encontrada.' using errcode = 'P0002';
  end if;
  if v_empresa.status in ('suspensa', 'encerrada') then
    raise exception 'Empresa suspensa ou encerrada não pode iniciar provisionamento.' using errcode = '23514';
  end if;
  if not exists (
    select 1 from public.assinaturas a
    join public.planos p on p.id = a.plano_id
    where a.empresa_id = p_empresa_id
      and a.status in ('trial', 'ativa')
      and p.ativo is true
  ) then
    raise exception 'Empresa sem assinatura trial/ativa vinculada a plano ativo.' using errcode = '23514';
  end if;

  insert into public.eventos_provisionamento (
    empresa_id, tipo, status, idempotency_key, tentativa, mensagem_segura
  ) values (
    p_empresa_id, 'solicitacao_manual_assistida', 'iniciado',
    p_idempotency_key, 1,
    'Solicitação registrada. A criação do projeto está desativada nesta etapa.'
  )
  on conflict (idempotency_key) do nothing
  returning * into v_event;

  if v_event.id is null then
    select * into v_event from public.eventos_provisionamento
    where idempotency_key = p_idempotency_key;
    return jsonb_build_object('ok', true, 'repeated', true,
      'event_id', v_event.id, 'status', v_event.status);
  end if;

  insert into public.auditoria_plataforma (
    ator_id, acao, entidade_tipo, entidade_id, resultado, metadados_minimos
  ) values (
    p_ator_id, 'solicitar_provisionamento', 'empresa', p_empresa_id,
    'sucesso', jsonb_build_object('evento_id', v_event.id,
      'modo', 'manual_assistido_sem_criacao_de_projeto')
  );

  return jsonb_build_object('ok', true, 'repeated', false,
    'event_id', v_event.id, 'status', v_event.status);
end;
$$;

-- Review and audit are also atomic, with row-level locking against double review.
create or replace function public.saas_revisar_provisionamento_atomico(
  p_event_id uuid,
  p_decisao text,
  p_ator_id uuid
) returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
declare
  v_event public.eventos_provisionamento%rowtype;
  v_empresa public.empresas%rowtype;
  v_next_status text;
  v_message text;
begin
  if p_ator_id is distinct from 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid then
    raise exception 'Administrador da plataforma inválido.' using errcode = '42501';
  end if;
  if p_decisao not in ('aprovar', 'rejeitar') then
    raise exception 'Decisão inválida.' using errcode = '22023';
  end if;

  select * into v_event from public.eventos_provisionamento
  where id = p_event_id for update;
  if not found then
    raise exception 'Solicitação não encontrada.' using errcode = 'P0002';
  end if;
  if v_event.tipo <> 'solicitacao_manual_assistida' or v_event.status <> 'iniciado' then
    raise exception 'Solicitação já analisada ou incompatível com este fluxo.' using errcode = '23514';
  end if;

  if p_decisao = 'aprovar' then
    select * into v_empresa from public.empresas
    where id = v_event.empresa_id for update;
    if not found or v_empresa.status in ('suspensa', 'encerrada') then
      raise exception 'Empresa suspensa, encerrada ou indisponível.' using errcode = '23514';
    end if;
    if not exists (
      select 1 from public.assinaturas a
      join public.planos p on p.id = a.plano_id
      where a.empresa_id = v_event.empresa_id
        and a.status in ('trial', 'ativa')
        and p.ativo is true
    ) then
      raise exception 'Aprovação exige assinatura trial/ativa e plano ativo.' using errcode = '23514';
    end if;
    v_next_status := 'aprovado';
    v_message := 'Solicitação validada pelo administrador. Nenhum projeto foi criado.';
  else
    v_next_status := 'rejeitado';
    v_message := 'Solicitação rejeitada pelo administrador. Nenhum projeto foi criado.';
  end if;

  update public.eventos_provisionamento
  set status = v_next_status, mensagem_segura = v_message, finalizado_em = now()
  where id = p_event_id;

  insert into public.auditoria_plataforma (
    ator_id, acao, entidade_tipo, entidade_id, resultado, metadados_minimos
  ) values (
    p_ator_id,
    case when p_decisao = 'aprovar'
      then 'aprovar_solicitacao_provisionamento'
      else 'rejeitar_solicitacao_provisionamento' end,
    'evento_provisionamento', p_event_id, 'sucesso',
    jsonb_build_object('empresa_id', v_event.empresa_id,
      'status', v_next_status, 'projeto_criado', false)
  );

  return jsonb_build_object('ok', true, 'status', v_next_status,
    'event_id', p_event_id, 'empresa_id', v_event.empresa_id);
end;
$$;

-- Make audit append-only for application roles, including service_role.
create or replace function public.saas_bloquear_mutacao_auditoria()
returns trigger
language plpgsql
set search_path = pg_catalog, public
as $$
begin
  raise exception 'A auditoria da plataforma é somente de acréscimo.'
    using errcode = '55000';
end;
$$;

drop trigger if exists trg_auditoria_plataforma_no_update_delete
  on public.auditoria_plataforma;
create trigger trg_auditoria_plataforma_no_update_delete
before update or delete on public.auditoria_plataforma
for each row execute function public.saas_bloquear_mutacao_auditoria();

drop trigger if exists trg_auditoria_plataforma_no_truncate
  on public.auditoria_plataforma;
create trigger trg_auditoria_plataforma_no_truncate
before truncate on public.auditoria_plataforma
for each statement execute function public.saas_bloquear_mutacao_auditoria();

revoke all on function public.saas_bloquear_mutacao_auditoria() from public, anon, authenticated, service_role;
revoke update, delete, truncate on public.auditoria_plataforma from service_role;

revoke all on function public.saas_solicitar_provisionamento_atomico(uuid, uuid, text) from public, anon, authenticated;
revoke all on function public.saas_revisar_provisionamento_atomico(uuid, text, uuid) from public, anon, authenticated;
grant execute on function public.saas_solicitar_provisionamento_atomico(uuid, uuid, text) to service_role;
grant execute on function public.saas_revisar_provisionamento_atomico(uuid, text, uuid) to service_role;
