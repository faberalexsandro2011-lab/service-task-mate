-- Reconstructed baseline for the SaaS control plane.
-- This migration creates only the control-plane schema. Later migrations
-- add review states, MFA hardening, atomic functions, and admin mutations.

create table public.empresas (
  id uuid primary key default gen_random_uuid(),
  nome_legal text not null,
  nome_exibicao text not null,
  slug text not null unique,
  documento_fiscal text,
  email_administrativo text not null,
  status text not null default 'provisionando',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint empresas_slug_check check (slug = lower(slug) and slug ~ '^[a-z0-9]+([_-][a-z0-9]+)*$'),
  constraint empresas_status_check check (status in ('ativa','suspensa','encerrada','provisionando'))
);

create table public.planos (
  id uuid primary key default gen_random_uuid(),
  codigo text not null unique,
  nome text not null,
  descricao text,
  limite_usuarios integer,
  limite_unidades integer,
  recursos jsonb not null default '{}'::jsonb,
  ativo boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint planos_limite_usuarios_check check (limite_usuarios is null or limite_usuarios >= 0),
  constraint planos_limite_unidades_check check (limite_unidades is null or limite_unidades >= 0)
);

create table public.assinaturas (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id) on delete restrict,
  plano_id uuid not null references public.planos(id) on delete restrict,
  status text not null default 'trial',
  inicio_em timestamptz not null default now(),
  periodo_atual_inicio timestamptz,
  periodo_atual_fim timestamptz,
  cancelada_em timestamptz,
  referencia_pagamento text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint assinaturas_status_check check (status in ('trial','ativa','atrasada','suspensa','cancelada','encerrada')),
  constraint assinaturas_check check (periodo_atual_fim is null or periodo_atual_inicio is null or periodo_atual_fim >= periodo_atual_inicio)
);

create table public.instancias (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id) on delete restrict,
  provedor text not null default 'supabase',
  project_ref text not null unique,
  project_url text not null,
  publishable_key_ref text,
  secret_ref text,
  ambiente text not null,
  status text not null default 'solicitada',
  versao_schema text,
  provisionada_em timestamptz,
  ultimo_health_check_em timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint instancias_ambiente_check check (ambiente in ('producao','homologacao')),
  constraint instancias_status_check check (status in ('solicitada','provisionando','ativa','erro','suspensa','encerrada'))
);

create table public.eventos_provisionamento (
  id uuid primary key default gen_random_uuid(),
  empresa_id uuid not null references public.empresas(id) on delete restrict,
  instancia_id uuid references public.instancias(id) on delete restrict,
  tipo text not null,
  status text not null,
  idempotency_key text not null unique,
  tentativa integer not null default 1,
  mensagem_segura text,
  iniciado_em timestamptz not null default now(),
  finalizado_em timestamptz,
  constraint eventos_provisionamento_check check (finalizado_em is null or finalizado_em >= iniciado_em),
  constraint eventos_provisionamento_tentativa_check check (tentativa > 0),
  constraint eventos_provisionamento_status_check check (status in ('iniciado','aprovado','rejeitado','concluido','falhou','repetido'))
);

create table public.auditoria_plataforma (
  id uuid primary key default gen_random_uuid(),
  ator_id uuid,
  acao text not null,
  entidade_tipo text not null,
  entidade_id uuid,
  resultado text not null,
  metadados_minimos jsonb not null default '{}'::jsonb,
  ocorrido_em timestamptz not null default now(),
  constraint auditoria_plataforma_resultado_check check (resultado in ('sucesso','falha','negado'))
);

create index assinaturas_empresa_id_idx on public.assinaturas(empresa_id);
create index assinaturas_plano_id_idx on public.assinaturas(plano_id);
create index instancias_empresa_id_idx on public.instancias(empresa_id);
create index eventos_provisionamento_empresa_id_idx on public.eventos_provisionamento(empresa_id);
create index eventos_provisionamento_instancia_id_idx on public.eventos_provisionamento(instancia_id);
create index auditoria_plataforma_entidade_idx on public.auditoria_plataforma(entidade_tipo, entidade_id);
create index auditoria_plataforma_ocorrido_em_idx on public.auditoria_plataforma(ocorrido_em desc);

alter table public.empresas enable row level security;
alter table public.planos enable row level security;
alter table public.assinaturas enable row level security;
alter table public.instancias enable row level security;
alter table public.eventos_provisionamento enable row level security;
alter table public.auditoria_plataforma enable row level security;

grant select, insert, update on public.empresas, public.planos to authenticated;
grant all privileges on public.empresas, public.planos, public.assinaturas,
  public.instancias, public.eventos_provisionamento, public.auditoria_plataforma to service_role;

create policy saas_admin_select_empresas on public.empresas
  for select to authenticated
  using (auth.uid() = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid);
create policy saas_admin_insert_empresas on public.empresas
  for insert to authenticated
  with check (auth.uid() = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid);
create policy saas_admin_update_empresas on public.empresas
  for update to authenticated
  using (auth.uid() = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid)
  with check (auth.uid() = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid);

create policy saas_admin_select_planos on public.planos
  for select to authenticated
  using (auth.uid() = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid);
create policy saas_admin_insert_planos on public.planos
  for insert to authenticated
  with check (auth.uid() = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid);
create policy saas_admin_update_planos on public.planos
  for update to authenticated
  using (auth.uid() = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid)
  with check (auth.uid() = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid);
