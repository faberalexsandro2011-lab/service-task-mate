
-- Recreate the Central OS operational schema in the SaaS test project.
-- Empty schema only: no production rows, user data, tokens, or file metadata are copied.
-- Every operational record is scoped to one company and, where applicable, one unit.

CREATE TABLE public.ordens_servico (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  unidade_id uuid NOT NULL,
  numero_os text,
  frota text NOT NULL,
  entrada text,
  descricao text,
  localizacao text,
  tecnico_email text,
  tecnico_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  tecnico_nome text,
  setor text,
  sequencia integer,
  status text NOT NULL DEFAULT 'pendente' CHECK (status IN ('pendente','em_andamento','concluida','cancelada')),
  data_inicio timestamptz,
  concluida_em timestamptz,
  classe_manutencao text,
  pecas_utilizadas text,
  notas_fecho text,
  valor_total numeric,
  criado_por_email text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  fechada_em timestamptz,
  fechada_por_email text,
  solicitacao_os boolean NOT NULL DEFAULT false,
  solicitacao_status text,
  solicitada_em timestamptz,
  regularizada_em timestamptz,
  regularizada_por_email text,
  numero_os_referencia text,
  os_vinculada_id uuid,
  fechada_por_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  CONSTRAINT ordens_servico_id_empresa_unique UNIQUE (id, empresa_id),
  CONSTRAINT ordens_servico_unidade_empresa_fkey FOREIGN KEY (unidade_id, empresa_id)
    REFERENCES public.unidades(id, empresa_id) ON DELETE RESTRICT,
  CONSTRAINT ordens_servico_os_vinculada_empresa_fkey FOREIGN KEY (os_vinculada_id, empresa_id)
    REFERENCES public.ordens_servico(id, empresa_id) ON DELETE SET NULL
);

CREATE TABLE public.pecas_catalogo (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  unidade_id uuid NOT NULL,
  nome text NOT NULL,
  ativo boolean NOT NULL DEFAULT true,
  estoque_atual integer NOT NULL DEFAULT 0 CHECK (estoque_atual >= 0),
  estoque_minimo integer NOT NULL DEFAULT 0 CHECK (estoque_minimo >= 0),
  criado_por_email text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT pecas_catalogo_id_empresa_unique UNIQUE (id, empresa_id),
  CONSTRAINT pecas_catalogo_unidade_nome_empresa_unique UNIQUE (unidade_id, nome, empresa_id),
  CONSTRAINT pecas_catalogo_unidade_empresa_fkey FOREIGN KEY (unidade_id, empresa_id)
    REFERENCES public.unidades(id, empresa_id) ON DELETE RESTRICT
);

CREATE TABLE public.estoque_movimentacoes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  unidade_id uuid NOT NULL,
  peca_id uuid NOT NULL,
  os_id uuid,
  tipo text NOT NULL CHECK (tipo IN ('entrada','consumo_os','ajuste')),
  quantidade integer NOT NULL CHECK (quantidade > 0),
  saldo_anterior integer NOT NULL CHECK (saldo_anterior >= 0),
  saldo_posterior integer NOT NULL CHECK (saldo_posterior >= 0),
  observacao text,
  usuario_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  usuario_email text,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT estoque_movimentacoes_unidade_empresa_fkey FOREIGN KEY (unidade_id, empresa_id)
    REFERENCES public.unidades(id, empresa_id) ON DELETE RESTRICT,
  CONSTRAINT estoque_movimentacoes_peca_empresa_fkey FOREIGN KEY (peca_id, empresa_id)
    REFERENCES public.pecas_catalogo(id, empresa_id) ON DELETE RESTRICT,
  CONSTRAINT estoque_movimentacoes_os_empresa_fkey FOREIGN KEY (os_id, empresa_id)
    REFERENCES public.ordens_servico(id, empresa_id) ON DELETE SET NULL
);

CREATE TABLE public.dispositivos_acesso (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  user_id uuid NOT NULL,
  device_id text NOT NULL,
  nome_dispositivo text NOT NULL DEFAULT 'Dispositivo sem nome',
  user_agent text,
  bloqueado boolean NOT NULL DEFAULT false,
  bloqueado_por uuid REFERENCES auth.users(id),
  bloqueado_em timestamptz,
  criado_em timestamptz NOT NULL DEFAULT now(),
  ultimo_acesso_em timestamptz NOT NULL DEFAULT now(),
  ultimo_ip inet,
  user_email text,
  CONSTRAINT dispositivos_acesso_membro_empresa_fkey FOREIGN KEY (empresa_id,user_id)
    REFERENCES public.empresa_membros(empresa_id,user_id) ON DELETE RESTRICT,
  CONSTRAINT dispositivos_acesso_empresa_user_device_unique UNIQUE (empresa_id,user_id,device_id)
);

CREATE TABLE public.historico_edicoes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  os_id uuid NOT NULL,
  acao text NOT NULL,
  detalhe text,
  usuario_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  usuario_email text,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT historico_edicoes_os_empresa_fkey FOREIGN KEY (os_id,empresa_id)
    REFERENCES public.ordens_servico(id,empresa_id) ON DELETE CASCADE
);

CREATE TABLE public.sessoes_dispositivo_ativas (
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  user_id uuid NOT NULL,
  device_id text NOT NULL,
  atualizado_em timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (empresa_id,user_id),
  CONSTRAINT sessoes_dispositivo_membro_empresa_fkey FOREIGN KEY (empresa_id,user_id)
    REFERENCES public.empresa_membros(empresa_id,user_id) ON DELETE CASCADE
);

CREATE TABLE public.central_maps_files (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  map_key uuid NOT NULL DEFAULT gen_random_uuid(),
  version integer NOT NULL DEFAULT 1 CHECK (version > 0),
  unit_name text NOT NULL,
  property_name text NOT NULL,
  display_name text NOT NULL,
  original_file_name text NOT NULL,
  storage_path text NOT NULL,
  file_size bigint NOT NULL CHECK (file_size > 0),
  mime_type text,
  file_extension text NOT NULL,
  uploaded_by uuid NOT NULL REFERENCES auth.users(id),
  is_current boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT central_maps_files_empresa_map_version_unique UNIQUE (empresa_id,map_key,version),
  CONSTRAINT central_maps_files_empresa_storage_path_unique UNIQUE (empresa_id,storage_path)
);

CREATE TABLE public.frotas (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  unidade_id uuid NOT NULL,
  numero text NOT NULL,
  tipo text NOT NULL CHECK (length(btrim(tipo)) > 0),
  marca text,
  modelo text,
  identificacao text,
  status text NOT NULL DEFAULT 'ativa' CHECK (status IN ('ativa','inativa','manutencao')),
  observacoes text,
  criado_por uuid REFERENCES auth.users(id) ON DELETE RESTRICT DEFAULT auth.uid(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  qr_publico_token uuid,
  CONSTRAINT frotas_id_empresa_unique UNIQUE (id,empresa_id),
  CONSTRAINT frotas_unidade_numero_empresa_unique UNIQUE (unidade_id,numero,empresa_id),
  CONSTRAINT frotas_unidade_empresa_fkey FOREIGN KEY (unidade_id,empresa_id)
    REFERENCES public.unidades(id,empresa_id) ON DELETE RESTRICT,
  CONSTRAINT frotas_qr_publico_token_unique UNIQUE (qr_publico_token)
);

CREATE TABLE public.componentes_frota (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  unidade_id uuid NOT NULL,
  tipo text NOT NULL CHECK (length(btrim(tipo)) > 0),
  fabricante text,
  modelo text,
  numero_serie text NOT NULL,
  status text NOT NULL DEFAULT 'disponivel'
    CHECK (status IN ('disponivel','instalado','manutencao','descartado','backup','transferencia_pendente')),
  observacoes text,
  criado_por uuid REFERENCES auth.users(id) ON DELETE RESTRICT DEFAULT auth.uid(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  localizacao_estoque text DEFAULT 'Estoque geral'
    CHECK (localizacao_estoque IS NULL OR length(trim(localizacao_estoque)) BETWEEN 1 AND 120),
  CONSTRAINT componentes_frota_id_empresa_unique UNIQUE (id,empresa_id),
  CONSTRAINT componentes_frota_unidade_empresa_fkey FOREIGN KEY (unidade_id,empresa_id)
    REFERENCES public.unidades(id,empresa_id) ON DELETE RESTRICT,
  CONSTRAINT componentes_frota_serie_empresa_unique UNIQUE (empresa_id,numero_serie)
);

CREATE TABLE public.instalacoes_frota (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  unidade_id uuid NOT NULL,
  frota_id uuid NOT NULL,
  componente_id uuid NOT NULL,
  instalado_em timestamptz NOT NULL DEFAULT now(),
  instalado_por uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT DEFAULT auth.uid(),
  instalado_por_email text,
  retirado_em timestamptz,
  retirado_por uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  retirado_por_email text,
  motivo_retirada text,
  status_apos_retirada text CHECK (status_apos_retirada IS NULL OR status_apos_retirada IN ('disponivel','manutencao','descartado','backup')),
  observacoes text,
  created_at timestamptz NOT NULL DEFAULT now(),
  instalado_por_nome text,
  retirado_por_nome text,
  CONSTRAINT instalacoes_frota_id_empresa_unique UNIQUE (id,empresa_id),
  CONSTRAINT instalacoes_frota_unidade_empresa_fkey FOREIGN KEY (unidade_id,empresa_id)
    REFERENCES public.unidades(id,empresa_id) ON DELETE RESTRICT,
  CONSTRAINT instalacoes_frota_frota_empresa_fkey FOREIGN KEY (frota_id,empresa_id)
    REFERENCES public.frotas(id,empresa_id) ON DELETE RESTRICT,
  CONSTRAINT instalacoes_frota_componente_empresa_fkey FOREIGN KEY (componente_id,empresa_id)
    REFERENCES public.componentes_frota(id,empresa_id) ON DELETE RESTRICT
);

CREATE TABLE public.movimentacoes_componentes_frota (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  unidade_id uuid NOT NULL,
  componente_id uuid NOT NULL,
  tipo text NOT NULL CHECK (tipo IN ('entrada','instalacao','retirada','transferencia','manutencao','descarte')),
  localizacao_origem text CHECK (localizacao_origem IS NULL OR length(trim(localizacao_origem)) BETWEEN 1 AND 120),
  localizacao_destino text CHECK (localizacao_destino IS NULL OR length(trim(localizacao_destino)) BETWEEN 1 AND 120),
  frota_id uuid,
  responsavel_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT DEFAULT auth.uid(),
  responsavel_email text,
  ocorrido_em timestamptz NOT NULL DEFAULT now(),
  observacoes text,
  CONSTRAINT movimentacoes_componentes_unidade_empresa_fkey FOREIGN KEY (unidade_id,empresa_id)
    REFERENCES public.unidades(id,empresa_id) ON DELETE RESTRICT,
  CONSTRAINT movimentacoes_componentes_componente_empresa_fkey FOREIGN KEY (componente_id,empresa_id)
    REFERENCES public.componentes_frota(id,empresa_id) ON DELETE RESTRICT,
  CONSTRAINT movimentacoes_componentes_frota_empresa_fkey FOREIGN KEY (frota_id,empresa_id)
    REFERENCES public.frotas(id,empresa_id) ON DELETE RESTRICT
);

CREATE TABLE public.transferencias_componentes_frota (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  componente_id uuid NOT NULL,
  unidade_origem_id uuid NOT NULL,
  unidade_destino_id uuid NOT NULL,
  status_anterior text NOT NULL CHECK (status_anterior IN ('disponivel','backup')),
  status text NOT NULL DEFAULT 'enviada' CHECK (status IN ('enviada','recebida','recusada','cancelada')),
  enviada_por uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  enviada_em timestamptz NOT NULL DEFAULT now(),
  recebida_por uuid REFERENCES auth.users(id) ON DELETE RESTRICT,
  recebida_em timestamptz,
  recusada_por uuid REFERENCES auth.users(id) ON DELETE RESTRICT,
  recusada_em timestamptz,
  motivo_recusa text,
  observacoes text,
  cancelada_por uuid REFERENCES auth.users(id) ON DELETE RESTRICT,
  cancelada_em timestamptz,
  CONSTRAINT transferencias_componente_empresa_fkey FOREIGN KEY (componente_id,empresa_id)
    REFERENCES public.componentes_frota(id,empresa_id) ON DELETE RESTRICT,
  CONSTRAINT transferencias_origem_empresa_fkey FOREIGN KEY (unidade_origem_id,empresa_id)
    REFERENCES public.unidades(id,empresa_id) ON DELETE RESTRICT,
  CONSTRAINT transferencias_destino_empresa_fkey FOREIGN KEY (unidade_destino_id,empresa_id)
    REFERENCES public.unidades(id,empresa_id) ON DELETE RESTRICT,
  CONSTRAINT transferencias_unidades_distintas_check CHECK (unidade_origem_id <> unidade_destino_id)
);

CREATE TABLE public.ct_motoristas (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  unidade_id uuid NOT NULL,
  matricula text NOT NULL CHECK (length(trim(matricula)) BETWEEN 1 AND 60),
  nome text NOT NULL CHECK (length(trim(nome)) BETWEEN 1 AND 120),
  ativo boolean NOT NULL DEFAULT true,
  ultimo_registro_em timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT ct_motoristas_id_empresa_unique UNIQUE (id,empresa_id),
  CONSTRAINT ct_motoristas_unidade_matricula_empresa_unique UNIQUE (unidade_id,matricula,empresa_id),
  CONSTRAINT ct_motoristas_unidade_empresa_fkey FOREIGN KEY (unidade_id,empresa_id)
    REFERENCES public.unidades(id,empresa_id) ON DELETE RESTRICT
);

CREATE TABLE public.ct_dispositivos (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  unidade_id uuid NOT NULL,
  frota_id uuid NOT NULL,
  nome text NOT NULL DEFAULT 'SOL 7' CHECK (length(trim(nome)) BETWEEN 1 AND 100),
  token_hash text NOT NULL UNIQUE,
  ativo boolean NOT NULL DEFAULT true,
  ultimo_acesso_em timestamptz,
  criado_por uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT ct_dispositivos_id_empresa_unique UNIQUE (id,empresa_id),
  CONSTRAINT ct_dispositivos_unidade_empresa_fkey FOREIGN KEY (unidade_id,empresa_id)
    REFERENCES public.unidades(id,empresa_id) ON DELETE RESTRICT,
  CONSTRAINT ct_dispositivos_frota_empresa_fkey FOREIGN KEY (frota_id,empresa_id)
    REFERENCES public.frotas(id,empresa_id) ON DELETE RESTRICT
);

CREATE TABLE public.ct_viagens (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  dispositivo_id uuid NOT NULL,
  unidade_id uuid NOT NULL,
  frota_id uuid NOT NULL,
  trip_uuid uuid NOT NULL,
  motorista_matricula text NOT NULL,
  motorista_nome text NOT NULL,
  origem text NOT NULL CHECK (length(trim(origem)) BETWEEN 1 AND 200),
  destino text NOT NULL CHECK (length(trim(destino)) BETWEEN 1 AND 200),
  tipo text NOT NULL CHECK (tipo IN ('LOADED','EMPTY')),
  started_at timestamptz NOT NULL,
  ended_at timestamptz,
  final_note text,
  status text NOT NULL CHECK (status IN ('IN_PROGRESS','COMPLETED')),
  recebido_em timestamptz NOT NULL DEFAULT now(),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT ct_viagens_id_empresa_unique UNIQUE (id,empresa_id),
  CONSTRAINT ct_viagens_dispositivo_empresa_fkey FOREIGN KEY (dispositivo_id,empresa_id)
    REFERENCES public.ct_dispositivos(id,empresa_id) ON DELETE RESTRICT,
  CONSTRAINT ct_viagens_unidade_empresa_fkey FOREIGN KEY (unidade_id,empresa_id)
    REFERENCES public.unidades(id,empresa_id) ON DELETE RESTRICT,
  CONSTRAINT ct_viagens_frota_empresa_fkey FOREIGN KEY (frota_id,empresa_id)
    REFERENCES public.frotas(id,empresa_id) ON DELETE RESTRICT,
  CONSTRAINT ct_viagens_dispositivo_trip_empresa_unique UNIQUE (dispositivo_id,trip_uuid,empresa_id),
  CONSTRAINT ct_viagens_tempo_valido CHECK (ended_at IS NULL OR ended_at >= started_at),
  CONSTRAINT ct_viagens_motorista_nonempty CHECK (
    length(trim(motorista_matricula)) BETWEEN 1 AND 60
    AND length(trim(motorista_nome)) BETWEEN 1 AND 120
  )
);

CREATE TABLE public.ct_viagem_equipamentos (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  viagem_id uuid NOT NULL,
  local_id bigint NOT NULL,
  nome text NOT NULL CHECK (length(trim(nome)) BETWEEN 1 AND 200),
  frota_item_id uuid,
  origem_cadastro text NOT NULL DEFAULT 'MANUAL',
  adicionado_em timestamptz NOT NULL,
  removido_em timestamptz,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT ct_viagem_equipamentos_viagem_empresa_fkey FOREIGN KEY (viagem_id,empresa_id)
    REFERENCES public.ct_viagens(id,empresa_id) ON DELETE CASCADE,
  CONSTRAINT ct_viagem_equipamentos_frota_empresa_fkey FOREIGN KEY (frota_item_id,empresa_id)
    REFERENCES public.frotas(id,empresa_id) ON DELETE SET NULL,
  CONSTRAINT ct_viagem_equipamentos_local_empresa_unique UNIQUE (viagem_id,local_id,empresa_id),
  CONSTRAINT ct_viagem_equipamentos_tempo_valido CHECK (removido_em IS NULL OR removido_em >= adicionado_em)
);

CREATE TABLE public.ct_viagem_eventos (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  viagem_id uuid NOT NULL,
  local_id bigint NOT NULL,
  equipamento_local_id bigint NOT NULL,
  acao text NOT NULL CHECK (acao IN ('ADDED','REMOVED')),
  ocorrido_em timestamptz NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT ct_viagem_eventos_viagem_empresa_fkey FOREIGN KEY (viagem_id,empresa_id)
    REFERENCES public.ct_viagens(id,empresa_id) ON DELETE CASCADE,
  CONSTRAINT ct_viagem_eventos_local_empresa_unique UNIQUE (viagem_id,local_id,empresa_id)
);

CREATE TABLE public.central_frota_auditoria (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  tabela text NOT NULL,
  registro_id uuid NOT NULL,
  acao text NOT NULL CHECK (acao IN ('UPDATE','DELETE')),
  dados_anteriores jsonb,
  dados_novos jsonb,
  usuario_id uuid REFERENCES auth.users(id) ON DELETE SET NULL,
  usuario_email text,
  ocorrido_em timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX ordens_servico_empresa_unidade_created_idx ON public.ordens_servico(empresa_id,unidade_id,created_at DESC);
CREATE INDEX ordens_servico_empresa_tecnico_idx ON public.ordens_servico(empresa_id,tecnico_id,status);
CREATE INDEX pecas_catalogo_empresa_unidade_idx ON public.pecas_catalogo(empresa_id,unidade_id,ativo);
CREATE INDEX estoque_movimentacoes_empresa_unidade_created_idx ON public.estoque_movimentacoes(empresa_id,unidade_id,created_at DESC);
CREATE INDEX frotas_empresa_unidade_idx ON public.frotas(empresa_id,unidade_id);
CREATE INDEX componentes_frota_empresa_unidade_status_idx ON public.componentes_frota(empresa_id,unidade_id,status);
CREATE INDEX instalacoes_frota_empresa_frota_idx ON public.instalacoes_frota(empresa_id,frota_id,retirado_em);
CREATE INDEX transferencias_frota_empresa_status_idx ON public.transferencias_componentes_frota(empresa_id,status);
CREATE INDEX ct_viagens_empresa_unidade_started_idx ON public.ct_viagens(empresa_id,unidade_id,started_at DESC);

ALTER TABLE public.ordens_servico ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pecas_catalogo ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.estoque_movimentacoes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.dispositivos_acesso ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.historico_edicoes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.sessoes_dispositivo_ativas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.central_maps_files ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.frotas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.componentes_frota ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.instalacoes_frota ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.movimentacoes_componentes_frota ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transferencias_componentes_frota ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ct_motoristas ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ct_dispositivos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ct_viagens ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ct_viagem_equipamentos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.ct_viagem_eventos ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.central_frota_auditoria ENABLE ROW LEVEL SECURITY;

-- Deliberately no authenticated policies yet: the mirrored schema is deny-by-default
-- until tenant-aware authorization policies and RPCs are implemented and tested.
COMMENT ON SCHEMA public IS 'SaaS test schema: tenant-scoped Central OS operational mirror; no production data.';
