-- Tenant identity foundation for the shared Central OS SaaS database.
-- Applied only to the SaaS test project nkkawojpnjdlwqmxlsto.
-- No customer records are seeded by this migration.

CREATE TABLE IF NOT EXISTS public.empresa_membros (
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  user_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE RESTRICT,
  papel_empresa text NOT NULL DEFAULT 'membro'
    CHECK (papel_empresa IN ('proprietario', 'admin', 'gestor', 'membro')),
  ativo boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (empresa_id, user_id)
);

CREATE TABLE IF NOT EXISTS public.unidades (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  empresa_id uuid NOT NULL REFERENCES public.empresas(id) ON DELETE RESTRICT,
  codigo text NOT NULL CHECK (codigo ~ '^[a-z][a-z0-9_-]{1,49}$'),
  nome text NOT NULL,
  ativa boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  CONSTRAINT unidades_empresa_codigo_unique UNIQUE (empresa_id, codigo),
  CONSTRAINT unidades_id_empresa_unique UNIQUE (id, empresa_id)
);

CREATE TABLE IF NOT EXISTS public.usuarios_unidades (
  empresa_id uuid NOT NULL,
  unidade_id uuid NOT NULL,
  user_id uuid NOT NULL,
  perfil text NOT NULL CHECK (perfil IN ('gestor', 'gestor_os', 'tecnico', 'visualizador')),
  ativo boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (user_id, unidade_id),
  CONSTRAINT usuarios_unidades_membro_fkey
    FOREIGN KEY (empresa_id, user_id)
    REFERENCES public.empresa_membros (empresa_id, user_id) ON DELETE RESTRICT,
  CONSTRAINT usuarios_unidades_unidade_empresa_fkey
    FOREIGN KEY (unidade_id, empresa_id)
    REFERENCES public.unidades (id, empresa_id) ON DELETE RESTRICT
);

CREATE INDEX IF NOT EXISTS empresa_membros_user_ativo_idx
  ON public.empresa_membros (user_id, ativo);
CREATE INDEX IF NOT EXISTS usuarios_unidades_empresa_user_idx
  ON public.usuarios_unidades (empresa_id, user_id, ativo);
CREATE INDEX IF NOT EXISTS usuarios_unidades_unidade_ativo_idx
  ON public.usuarios_unidades (unidade_id, ativo);

ALTER TABLE public.empresa_membros ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.unidades ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.usuarios_unidades ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION private.saas_user_is_company_member(p_empresa_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public
AS $function$
  SELECT (SELECT auth.uid()) IS NOT NULL
     AND EXISTS (
       SELECT 1
       FROM public.empresa_membros em
       WHERE em.empresa_id = p_empresa_id
         AND em.user_id = (SELECT auth.uid())
         AND em.ativo = true
     );
$function$;

CREATE OR REPLACE FUNCTION private.saas_user_is_company_admin(p_empresa_id uuid)
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = pg_catalog, public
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
$function$;

REVOKE ALL ON FUNCTION private.saas_user_is_company_member(uuid) FROM PUBLIC, anon;
REVOKE ALL ON FUNCTION private.saas_user_is_company_admin(uuid) FROM PUBLIC, anon;
GRANT USAGE ON SCHEMA private TO authenticated;
GRANT EXECUTE ON FUNCTION private.saas_user_is_company_member(uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION private.saas_user_is_company_admin(uuid) TO authenticated;

DROP POLICY IF EXISTS empresas_membro_visualiza_propria_empresa ON public.empresas;
CREATE POLICY empresas_membro_visualiza_propria_empresa
  ON public.empresas FOR SELECT TO authenticated
  USING (private.saas_user_is_company_member(id));

DROP POLICY IF EXISTS empresa_membros_visualiza_proprios_vinculos ON public.empresa_membros;
CREATE POLICY empresa_membros_visualiza_proprios_vinculos
  ON public.empresa_membros FOR SELECT TO authenticated
  USING (
    user_id = (SELECT auth.uid())
    OR private.saas_user_is_company_admin(empresa_id)
  );

DROP POLICY IF EXISTS unidades_membro_visualiza_unidades ON public.unidades;
CREATE POLICY unidades_membro_visualiza_unidades
  ON public.unidades FOR SELECT TO authenticated
  USING (private.saas_user_is_company_member(empresa_id));

DROP POLICY IF EXISTS unidades_admin_empresa_insere ON public.unidades;
CREATE POLICY unidades_admin_empresa_insere
  ON public.unidades FOR INSERT TO authenticated
  WITH CHECK (private.saas_user_is_company_admin(empresa_id));

DROP POLICY IF EXISTS unidades_admin_empresa_atualiza ON public.unidades;
CREATE POLICY unidades_admin_empresa_atualiza
  ON public.unidades FOR UPDATE TO authenticated
  USING (private.saas_user_is_company_admin(empresa_id))
  WITH CHECK (private.saas_user_is_company_admin(empresa_id));

DROP POLICY IF EXISTS unidades_admin_empresa_exclui ON public.unidades;
CREATE POLICY unidades_admin_empresa_exclui
  ON public.unidades FOR DELETE TO authenticated
  USING (private.saas_user_is_company_admin(empresa_id));

DROP POLICY IF EXISTS usuarios_unidades_visualiza_vinculos ON public.usuarios_unidades;
CREATE POLICY usuarios_unidades_visualiza_vinculos
  ON public.usuarios_unidades FOR SELECT TO authenticated
  USING (
    user_id = (SELECT auth.uid())
    OR private.saas_user_is_company_admin(empresa_id)
  );

DROP POLICY IF EXISTS usuarios_unidades_admin_empresa_insere ON public.usuarios_unidades;
CREATE POLICY usuarios_unidades_admin_empresa_insere
  ON public.usuarios_unidades FOR INSERT TO authenticated
  WITH CHECK (private.saas_user_is_company_admin(empresa_id));

DROP POLICY IF EXISTS usuarios_unidades_admin_empresa_atualiza ON public.usuarios_unidades;
CREATE POLICY usuarios_unidades_admin_empresa_atualiza
  ON public.usuarios_unidades FOR UPDATE TO authenticated
  USING (private.saas_user_is_company_admin(empresa_id))
  WITH CHECK (private.saas_user_is_company_admin(empresa_id));

DROP POLICY IF EXISTS usuarios_unidades_admin_empresa_exclui ON public.usuarios_unidades;
CREATE POLICY usuarios_unidades_admin_empresa_exclui
  ON public.usuarios_unidades FOR DELETE TO authenticated
  USING (private.saas_user_is_company_admin(empresa_id));

COMMENT ON TABLE public.empresa_membros IS
  'Vínculo de usuários com empresas no SaaS compartilhado; não substitui os vínculos por unidade.';
COMMENT ON TABLE public.unidades IS
  'Unidades operacionais pertencentes a uma empresa SaaS.';
COMMENT ON TABLE public.usuarios_unidades IS
  'Perfis e vínculos de usuários por unidade, com empresa validada por chaves estrangeiras compostas.';
