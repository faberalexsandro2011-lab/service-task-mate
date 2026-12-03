
-- Tenant-aware authorization helpers for the mirrored operational modules.
CREATE OR REPLACE FUNCTION private.saas_user_has_unit_role(
  p_empresa_id uuid,
  p_unidade_id uuid,
  p_roles text[]
) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public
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
$function$;

CREATE OR REPLACE FUNCTION private.saas_user_can_read_os(
  p_empresa_id uuid,
  p_unidade_id uuid,
  p_tecnico_id uuid,
  p_tecnico_email text
) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public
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
$function$;

CREATE OR REPLACE FUNCTION private.saas_user_can_manage_unit(
  p_empresa_id uuid,
  p_unidade_id uuid
) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public
AS $function$
  SELECT private.saas_user_is_company_admin(p_empresa_id)
     OR private.saas_user_has_unit_role(p_empresa_id,p_unidade_id,ARRAY['admin_unidade','gestor']);
$function$;

CREATE OR REPLACE FUNCTION private.saas_user_can_create_os(
  p_empresa_id uuid,
  p_unidade_id uuid
) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public
AS $function$
  SELECT private.saas_user_is_company_admin(p_empresa_id)
     OR private.saas_user_has_unit_role(p_empresa_id,p_unidade_id,ARRAY['admin_unidade','gestor','gestor_os']);
$function$;

CREATE OR REPLACE FUNCTION private.saas_user_can_manage_fleet(
  p_empresa_id uuid,
  p_unidade_id uuid
) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public
AS $function$
  SELECT private.saas_user_is_company_admin(p_empresa_id)
     OR private.saas_user_has_unit_role(p_empresa_id,p_unidade_id,ARRAY['admin_unidade','gestor','tecnico']);
$function$;

CREATE OR REPLACE FUNCTION private.saas_user_can_manage_stock(
  p_empresa_id uuid,
  p_unidade_id uuid
) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public
AS $function$
  SELECT private.saas_user_is_company_admin(p_empresa_id)
     OR private.saas_user_has_unit_role(p_empresa_id,p_unidade_id,ARRAY['admin_unidade','gestor']);
$function$;

CREATE OR REPLACE FUNCTION private.saas_user_can_transfer_fleet(
  p_empresa_id uuid,
  p_unidade_id uuid
) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public
AS $function$
  SELECT private.saas_user_is_company_admin(p_empresa_id)
     OR private.saas_user_has_unit_role(p_empresa_id,p_unidade_id,ARRAY['admin_unidade','gestor']);
$function$;

REVOKE ALL ON FUNCTION private.saas_user_has_unit_role(uuid,uuid,text[]) FROM PUBLIC,anon;
REVOKE ALL ON FUNCTION private.saas_user_can_read_os(uuid,uuid,uuid,text) FROM PUBLIC,anon;
REVOKE ALL ON FUNCTION private.saas_user_can_manage_unit(uuid,uuid) FROM PUBLIC,anon;
REVOKE ALL ON FUNCTION private.saas_user_can_create_os(uuid,uuid) FROM PUBLIC,anon;
REVOKE ALL ON FUNCTION private.saas_user_can_manage_fleet(uuid,uuid) FROM PUBLIC,anon;
REVOKE ALL ON FUNCTION private.saas_user_can_manage_stock(uuid,uuid) FROM PUBLIC,anon;
REVOKE ALL ON FUNCTION private.saas_user_can_transfer_fleet(uuid,uuid) FROM PUBLIC,anon;
GRANT USAGE ON SCHEMA private TO authenticated;
GRANT EXECUTE ON FUNCTION private.saas_user_has_unit_role(uuid,uuid,text[]) TO authenticated;
GRANT EXECUTE ON FUNCTION private.saas_user_can_read_os(uuid,uuid,uuid,text) TO authenticated;
GRANT EXECUTE ON FUNCTION private.saas_user_can_manage_unit(uuid,uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION private.saas_user_can_create_os(uuid,uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION private.saas_user_can_manage_fleet(uuid,uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION private.saas_user_can_manage_stock(uuid,uuid) TO authenticated;
GRANT EXECUTE ON FUNCTION private.saas_user_can_transfer_fleet(uuid,uuid) TO authenticated;

-- Work orders: company managers can read across units; unit managers create/update/delete
-- only in their own unit; technicians can update only assigned work orders.
CREATE POLICY os_empresa_leitura ON public.ordens_servico
  FOR SELECT TO authenticated
  USING (private.saas_user_can_read_os(empresa_id,unidade_id,tecnico_id,tecnico_email));
CREATE POLICY os_empresa_criacao ON public.ordens_servico
  FOR INSERT TO authenticated
  WITH CHECK (private.saas_user_can_create_os(empresa_id,unidade_id));
CREATE POLICY os_empresa_gestao_unidade ON public.ordens_servico
  FOR UPDATE TO authenticated
  USING (
    private.saas_user_can_manage_unit(empresa_id,unidade_id)
    OR (
      private.saas_user_has_unit_role(empresa_id,unidade_id,ARRAY['tecnico'])
      AND (tecnico_id=(SELECT auth.uid()) OR lower(coalesce(tecnico_email,''))=lower(coalesce((SELECT auth.jwt())->>'email','')))
    )
  )
  WITH CHECK (
    private.saas_user_can_manage_unit(empresa_id,unidade_id)
    OR (
      private.saas_user_has_unit_role(empresa_id,unidade_id,ARRAY['tecnico'])
      AND (tecnico_id=(SELECT auth.uid()) OR lower(coalesce(tecnico_email,''))=lower(coalesce((SELECT auth.jwt())->>'email','')))
    )
  );
CREATE POLICY os_empresa_exclusao_unidade ON public.ordens_servico
  FOR DELETE TO authenticated
  USING (private.saas_user_can_manage_unit(empresa_id,unidade_id));

-- Stock: company and unit scoped; only company/unit managers can change stock.
CREATE POLICY pecas_empresa_leitura ON public.pecas_catalogo
  FOR SELECT TO authenticated
  USING (private.saas_user_is_company_member(empresa_id));
CREATE POLICY pecas_empresa_gestao ON public.pecas_catalogo
  FOR ALL TO authenticated
  USING (private.saas_user_can_manage_stock(empresa_id,unidade_id))
  WITH CHECK (private.saas_user_can_manage_stock(empresa_id,unidade_id));

CREATE POLICY estoque_mov_empresa_leitura ON public.estoque_movimentacoes
  FOR SELECT TO authenticated
  USING (private.saas_user_is_company_member(empresa_id));
CREATE POLICY estoque_mov_empresa_insercao ON public.estoque_movimentacoes
  FOR INSERT TO authenticated
  WITH CHECK (
    usuario_id=(SELECT auth.uid())
    AND private.saas_user_can_manage_stock(empresa_id,unidade_id)
  );

-- Fleet master data is visible to company members. Technicians may register/edit
-- fleet and components in their unit; transfers and stock management remain manager-only.
CREATE POLICY frotas_empresa_leitura ON public.frotas
  FOR SELECT TO authenticated
  USING (private.saas_user_is_company_member(empresa_id));
CREATE POLICY frotas_empresa_insercao ON public.frotas
  FOR INSERT TO authenticated
  WITH CHECK (criado_por=(SELECT auth.uid()) AND private.saas_user_can_manage_fleet(empresa_id,unidade_id));
CREATE POLICY frotas_empresa_atualizacao ON public.frotas
  FOR UPDATE TO authenticated
  USING (private.saas_user_can_manage_fleet(empresa_id,unidade_id))
  WITH CHECK (private.saas_user_can_manage_fleet(empresa_id,unidade_id));

CREATE POLICY componentes_empresa_leitura ON public.componentes_frota
  FOR SELECT TO authenticated
  USING (private.saas_user_is_company_member(empresa_id));
CREATE POLICY componentes_empresa_insercao ON public.componentes_frota
  FOR INSERT TO authenticated
  WITH CHECK (criado_por=(SELECT auth.uid()) AND private.saas_user_can_manage_fleet(empresa_id,unidade_id));
CREATE POLICY componentes_empresa_atualizacao ON public.componentes_frota
  FOR UPDATE TO authenticated
  USING (private.saas_user_can_manage_fleet(empresa_id,unidade_id))
  WITH CHECK (private.saas_user_can_manage_fleet(empresa_id,unidade_id));

CREATE POLICY instalacoes_empresa_leitura ON public.instalacoes_frota
  FOR SELECT TO authenticated
  USING (private.saas_user_is_company_member(empresa_id));
CREATE POLICY instalacoes_empresa_insercao ON public.instalacoes_frota
  FOR INSERT TO authenticated
  WITH CHECK (instalado_por=(SELECT auth.uid()) AND private.saas_user_can_manage_fleet(empresa_id,unidade_id));
CREATE POLICY instalacoes_empresa_atualizacao ON public.instalacoes_frota
  FOR UPDATE TO authenticated
  USING (private.saas_user_can_manage_fleet(empresa_id,unidade_id))
  WITH CHECK (private.saas_user_can_manage_fleet(empresa_id,unidade_id));

CREATE POLICY movimentacoes_componentes_empresa_leitura ON public.movimentacoes_componentes_frota
  FOR SELECT TO authenticated
  USING (private.saas_user_is_company_member(empresa_id));
CREATE POLICY movimentacoes_componentes_empresa_insercao ON public.movimentacoes_componentes_frota
  FOR INSERT TO authenticated
  WITH CHECK (responsavel_id=(SELECT auth.uid()) AND private.saas_user_can_manage_fleet(empresa_id,unidade_id));

CREATE POLICY transferencias_empresa_leitura ON public.transferencias_componentes_frota
  FOR SELECT TO authenticated
  USING (
    private.saas_user_is_company_member(empresa_id)
    AND (
      private.saas_user_can_transfer_fleet(empresa_id,unidade_origem_id)
      OR private.saas_user_can_transfer_fleet(empresa_id,unidade_destino_id)
    )
  );
CREATE POLICY transferencias_empresa_insercao ON public.transferencias_componentes_frota
  FOR INSERT TO authenticated
  WITH CHECK (
    enviada_por=(SELECT auth.uid())
    AND private.saas_user_can_transfer_fleet(empresa_id,unidade_origem_id)
    AND private.saas_user_can_transfer_fleet(empresa_id,unidade_destino_id)
  );
CREATE POLICY transferencias_empresa_atualizacao ON public.transferencias_componentes_frota
  FOR UPDATE TO authenticated
  USING (
    private.saas_user_can_transfer_fleet(empresa_id,unidade_origem_id)
    OR private.saas_user_can_transfer_fleet(empresa_id,unidade_destino_id)
  )
  WITH CHECK (
    private.saas_user_can_transfer_fleet(empresa_id,unidade_origem_id)
    OR private.saas_user_can_transfer_fleet(empresa_id,unidade_destino_id)
  );

-- User/device controls are scoped to the signed-in member or a company administrator.
CREATE POLICY dispositivos_acesso_proprio_ou_admin ON public.dispositivos_acesso
  FOR SELECT TO authenticated
  USING (user_id=(SELECT auth.uid()) OR private.saas_user_is_company_admin(empresa_id));
CREATE POLICY dispositivos_acesso_admin_gestao ON public.dispositivos_acesso
  FOR ALL TO authenticated
  USING (private.saas_user_is_company_admin(empresa_id))
  WITH CHECK (private.saas_user_is_company_admin(empresa_id));
CREATE POLICY sessoes_dispositivo_proprias ON public.sessoes_dispositivo_ativas
  FOR ALL TO authenticated
  USING (user_id=(SELECT auth.uid()) AND private.saas_user_is_company_member(empresa_id))
  WITH CHECK (user_id=(SELECT auth.uid()) AND private.saas_user_is_company_member(empresa_id));

-- Audit and map metadata are company isolated. Audit writes remain server-only.
CREATE POLICY historico_os_empresa_leitura ON public.historico_edicoes
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.ordens_servico os
      WHERE os.id=historico_edicoes.os_id
        AND os.empresa_id=historico_edicoes.empresa_id
        AND private.saas_user_can_read_os(os.empresa_id,os.unidade_id,os.tecnico_id,os.tecnico_email)
    )
  );
CREATE POLICY mapas_empresa_leitura ON public.central_maps_files
  FOR SELECT TO authenticated
  USING (private.saas_user_is_company_member(empresa_id));
CREATE POLICY mapas_empresa_gestao ON public.central_maps_files
  FOR ALL TO authenticated
  USING (private.saas_user_is_company_admin(empresa_id))
  WITH CHECK (private.saas_user_is_company_admin(empresa_id));

-- Central Transporte trips are ingested by trusted device/server endpoints only.
-- Client-facing reads are restricted to company managers; event/equipment writes stay server-side.
CREATE POLICY ct_motoristas_empresa_leitura ON public.ct_motoristas
  FOR SELECT TO authenticated
  USING (private.saas_user_is_company_member(empresa_id));
CREATE POLICY ct_motoristas_empresa_gestao ON public.ct_motoristas
  FOR ALL TO authenticated
  USING (private.saas_user_can_manage_stock(empresa_id,unidade_id))
  WITH CHECK (private.saas_user_can_manage_stock(empresa_id,unidade_id));
CREATE POLICY ct_dispositivos_empresa_gestao ON public.ct_dispositivos
  FOR ALL TO authenticated
  USING (private.saas_user_can_manage_stock(empresa_id,unidade_id))
  WITH CHECK (private.saas_user_can_manage_stock(empresa_id,unidade_id));
CREATE POLICY ct_viagens_empresa_leitura ON public.ct_viagens
  FOR SELECT TO authenticated
  USING (private.saas_user_is_company_member(empresa_id));
