-- REFERENCE SNAPSHOT ONLY — NOT A COMPLETE OR EXECUTABLE BASELINE.
-- Captured from Supabase SaaS TEST project nkkawojpnjdlwqmxlsto on 2026-12-08.
-- Contains core SaaS table definitions and constraints only.
-- Does NOT include functions, grants, RLS policies, indexes, triggers, storage
-- configuration, seed/admin identities, or operational Central OS tables.
-- Do not apply this file to an existing project. Rebuild/test a complete baseline
-- in a separate disposable Supabase project after all dependent objects are added.

SET search_path = public, auth, pg_catalog;

CREATE TABLE public.empresas (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  nome_legal text NOT NULL,
  nome_exibicao text NOT NULL,
  slug text NOT NULL,
  documento_fiscal text,
  email_administrativo text NOT NULL,
  status text DEFAULT 'provisionando'::text NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT empresas_pkey PRIMARY KEY (id),
  CONSTRAINT empresas_slug_check CHECK (((slug = lower(slug)) AND (slug ~ '^[a-z0-9]+([_-][a-z0-9]+)*$'::text))),
  CONSTRAINT empresas_slug_key UNIQUE (slug),
  CONSTRAINT empresas_status_check CHECK ((status = ANY (ARRAY['ativa'::text, 'suspensa'::text, 'encerrada'::text, 'provisionando'::text])))
);
ALTER TABLE public.empresas ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.planos (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  codigo text NOT NULL,
  nome text NOT NULL,
  descricao text,
  limite_usuarios integer,
  limite_unidades integer,
  recursos jsonb DEFAULT '{}'::jsonb NOT NULL,
  ativo boolean DEFAULT true NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT planos_codigo_key UNIQUE (codigo),
  CONSTRAINT planos_limite_unidades_check CHECK (((limite_unidades IS NULL) OR (limite_unidades >= 0))),
  CONSTRAINT planos_limite_usuarios_check CHECK (((limite_usuarios IS NULL) OR (limite_usuarios >= 0))),
  CONSTRAINT planos_pkey PRIMARY KEY (id)
);
ALTER TABLE public.planos ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.platform_admins (
  user_id uuid NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT platform_admins_pkey PRIMARY KEY (user_id),
  CONSTRAINT platform_admins_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT
);
ALTER TABLE public.platform_admins ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.empresa_membros (
  empresa_id uuid NOT NULL,
  user_id uuid NOT NULL,
  papel_empresa text DEFAULT 'membro'::text NOT NULL,
  ativo boolean DEFAULT true NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT empresa_membros_empresa_id_fkey FOREIGN KEY (empresa_id) REFERENCES empresas(id) ON DELETE RESTRICT,
  CONSTRAINT empresa_membros_papel_empresa_check CHECK ((papel_empresa = ANY (ARRAY['proprietario'::text, 'admin'::text, 'gestor'::text, 'membro'::text]))),
  CONSTRAINT empresa_membros_pkey PRIMARY KEY (empresa_id, user_id),
  CONSTRAINT empresa_membros_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE RESTRICT
);
ALTER TABLE public.empresa_membros ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.unidades (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  empresa_id uuid NOT NULL,
  codigo text NOT NULL,
  nome text NOT NULL,
  ativa boolean DEFAULT true NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT unidades_codigo_check CHECK ((codigo ~ '^[a-z][a-z0-9_-]{1,49}$'::text)),
  CONSTRAINT unidades_empresa_codigo_unique UNIQUE (empresa_id, codigo),
  CONSTRAINT unidades_empresa_id_fkey FOREIGN KEY (empresa_id) REFERENCES empresas(id) ON DELETE RESTRICT,
  CONSTRAINT unidades_id_empresa_unique UNIQUE (id, empresa_id),
  CONSTRAINT unidades_pkey PRIMARY KEY (id)
);
ALTER TABLE public.unidades ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.usuarios_unidades (
  empresa_id uuid NOT NULL,
  unidade_id uuid NOT NULL,
  user_id uuid NOT NULL,
  perfil text NOT NULL,
  ativo boolean DEFAULT true NOT NULL,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT usuarios_unidades_membro_fkey FOREIGN KEY (empresa_id, user_id) REFERENCES empresa_membros(empresa_id, user_id) ON DELETE RESTRICT,
  CONSTRAINT usuarios_unidades_perfil_check CHECK ((perfil = ANY (ARRAY['admin_unidade'::text, 'gestor'::text, 'gestor_os'::text, 'tecnico'::text, 'visualizador'::text]))),
  CONSTRAINT usuarios_unidades_pkey PRIMARY KEY (user_id, unidade_id),
  CONSTRAINT usuarios_unidades_unidade_empresa_fkey FOREIGN KEY (unidade_id, empresa_id) REFERENCES unidades(id, empresa_id) ON DELETE RESTRICT
);
ALTER TABLE public.usuarios_unidades ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.assinaturas (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  empresa_id uuid NOT NULL,
  plano_id uuid NOT NULL,
  status text DEFAULT 'trial'::text NOT NULL,
  inicio_em timestamp with time zone DEFAULT now() NOT NULL,
  periodo_atual_inicio timestamp with time zone,
  periodo_atual_fim timestamp with time zone,
  cancelada_em timestamp with time zone,
  referencia_pagamento text,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT assinaturas_empresa_id_fkey FOREIGN KEY (empresa_id) REFERENCES empresas(id) ON DELETE RESTRICT,
  CONSTRAINT assinaturas_periodo_check CHECK (((periodo_atual_fim IS NULL) OR (periodo_atual_inicio IS NULL) OR (periodo_atual_fim >= periodo_atual_inicio))),
  CONSTRAINT assinaturas_pkey PRIMARY KEY (id),
  CONSTRAINT assinaturas_plano_id_fkey FOREIGN KEY (plano_id) REFERENCES planos(id) ON DELETE RESTRICT,
  CONSTRAINT assinaturas_status_check CHECK ((status = ANY (ARRAY['trial'::text, 'ativa'::text, 'atrasada'::text, 'suspensa'::text, 'cancelada'::text, 'encerrada'::text])))
);
ALTER TABLE public.assinaturas ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.instancias (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  empresa_id uuid NOT NULL,
  provedor text DEFAULT 'supabase'::text NOT NULL,
  project_ref text NOT NULL,
  project_url text NOT NULL,
  publishable_key_ref text,
  secret_ref text,
  ambiente text NOT NULL,
  status text DEFAULT 'solicitada'::text NOT NULL,
  versao_schema text,
  provisionada_em timestamp with time zone,
  ultimo_health_check_em timestamp with time zone,
  created_at timestamp with time zone DEFAULT now() NOT NULL,
  updated_at timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT instancias_ambiente_check CHECK ((ambiente = ANY (ARRAY['producao'::text, 'homologacao'::text]))),
  CONSTRAINT instancias_empresa_id_fkey FOREIGN KEY (empresa_id) REFERENCES empresas(id) ON DELETE RESTRICT,
  CONSTRAINT instancias_pkey PRIMARY KEY (id),
  CONSTRAINT instancias_project_ref_key UNIQUE (project_ref),
  CONSTRAINT instancias_status_check CHECK ((status = ANY (ARRAY['solicitada'::text, 'provisionando'::text, 'ativa'::text, 'erro'::text, 'suspensa'::text, 'encerrada'::text])))
);
ALTER TABLE public.instancias ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.auditoria_plataforma (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  ator_id uuid,
  acao text NOT NULL,
  entidade_tipo text NOT NULL,
  entidade_id uuid,
  resultado text NOT NULL,
  metadados_minimos jsonb DEFAULT '{}'::jsonb NOT NULL,
  ocorrido_em timestamp with time zone DEFAULT now() NOT NULL,
  ator_email text,
  CONSTRAINT auditoria_plataforma_pkey PRIMARY KEY (id),
  CONSTRAINT auditoria_plataforma_resultado_check CHECK ((resultado = ANY (ARRAY['sucesso'::text, 'falha'::text, 'negado'::text])))
);
ALTER TABLE public.auditoria_plataforma ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.eventos_provisionamento (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  empresa_id uuid NOT NULL,
  instancia_id uuid,
  tipo text NOT NULL,
  status text NOT NULL,
  idempotency_key text NOT NULL,
  tentativa integer DEFAULT 1 NOT NULL,
  mensagem_segura text,
  iniciado_em timestamp with time zone DEFAULT now() NOT NULL,
  finalizado_em timestamp with time zone,
  ator_id uuid,
  ator_nome text,
  CONSTRAINT eventos_provisionamento_ator_id_fkey FOREIGN KEY (ator_id) REFERENCES auth.users(id) ON DELETE SET NULL,
  CONSTRAINT eventos_provisionamento_empresa_id_fkey FOREIGN KEY (empresa_id) REFERENCES empresas(id) ON DELETE RESTRICT,
  CONSTRAINT eventos_provisionamento_idempotency_key_key UNIQUE (idempotency_key),
  CONSTRAINT eventos_provisionamento_instancia_id_fkey FOREIGN KEY (instancia_id) REFERENCES instancias(id) ON DELETE RESTRICT,
  CONSTRAINT eventos_provisionamento_periodo_check CHECK (((finalizado_em IS NULL) OR (finalizado_em >= iniciado_em))),
  CONSTRAINT eventos_provisionamento_pkey PRIMARY KEY (id),
  CONSTRAINT eventos_provisionamento_status_check CHECK ((status = ANY (ARRAY['iniciado'::text, 'aprovado'::text, 'rejeitado'::text, 'concluido'::text, 'falhou'::text, 'repetido'::text]))),
  CONSTRAINT eventos_provisionamento_tentativa_check CHECK ((tentativa > 0))
);
ALTER TABLE public.eventos_provisionamento ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.dispositivos_acesso (
  id uuid DEFAULT gen_random_uuid() NOT NULL,
  empresa_id uuid NOT NULL,
  user_id uuid NOT NULL,
  device_id text NOT NULL,
  nome_dispositivo text DEFAULT 'Dispositivo sem nome'::text NOT NULL,
  user_agent text,
  bloqueado boolean DEFAULT false NOT NULL,
  bloqueado_por uuid,
  bloqueado_em timestamp with time zone,
  criado_em timestamp with time zone DEFAULT now() NOT NULL,
  ultimo_acesso_em timestamp with time zone DEFAULT now() NOT NULL,
  ultimo_ip inet,
  user_email text,
  CONSTRAINT dispositivos_acesso_bloqueado_por_fkey FOREIGN KEY (bloqueado_por) REFERENCES auth.users(id),
  CONSTRAINT dispositivos_acesso_empresa_id_fkey FOREIGN KEY (empresa_id) REFERENCES empresas(id) ON DELETE RESTRICT,
  CONSTRAINT dispositivos_acesso_empresa_user_device_unique UNIQUE (empresa_id, user_id, device_id),
  CONSTRAINT dispositivos_acesso_membro_empresa_fkey FOREIGN KEY (empresa_id, user_id) REFERENCES empresa_membros(empresa_id, user_id) ON DELETE RESTRICT,
  CONSTRAINT dispositivos_acesso_pkey PRIMARY KEY (id)
);
ALTER TABLE public.dispositivos_acesso ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.sessoes_dispositivo_ativas (
  empresa_id uuid NOT NULL,
  user_id uuid NOT NULL,
  device_id text NOT NULL,
  atualizado_em timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT sessoes_dispositivo_ativas_empresa_id_fkey FOREIGN KEY (empresa_id) REFERENCES empresas(id) ON DELETE RESTRICT,
  CONSTRAINT sessoes_dispositivo_ativas_pkey PRIMARY KEY (empresa_id, user_id),
  CONSTRAINT sessoes_dispositivo_membro_empresa_fkey FOREIGN KEY (empresa_id, user_id) REFERENCES empresa_membros(empresa_id, user_id) ON DELETE CASCADE
);
ALTER TABLE public.sessoes_dispositivo_ativas ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.platform_admin_sessoes_dispositivo (
  user_id uuid NOT NULL,
  device_id text NOT NULL,
  atualizado_em timestamp with time zone DEFAULT now() NOT NULL,
  CONSTRAINT platform_admin_sessoes_dispositivo_pkey PRIMARY KEY (user_id),
  CONSTRAINT platform_admin_sessoes_dispositivo_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE
);
ALTER TABLE public.platform_admin_sessoes_dispositivo ENABLE ROW LEVEL SECURITY;
