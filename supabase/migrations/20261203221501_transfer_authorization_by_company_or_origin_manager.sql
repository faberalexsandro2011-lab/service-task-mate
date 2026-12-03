
CREATE OR REPLACE FUNCTION private.saas_user_can_transfer_fleet(
  p_empresa_id uuid,
  p_unidade_id uuid
) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public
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
$function$;
REVOKE ALL ON FUNCTION private.saas_user_can_transfer_fleet(uuid,uuid) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION private.saas_user_can_transfer_fleet(uuid,uuid) TO authenticated;

DROP POLICY IF EXISTS transferencias_empresa_insercao ON public.transferencias_componentes_frota;
CREATE POLICY transferencias_empresa_insercao ON public.transferencias_componentes_frota
  FOR INSERT TO authenticated
  WITH CHECK (
    enviada_por=(SELECT auth.uid())
    AND private.saas_user_can_transfer_fleet(empresa_id,unidade_origem_id)
  );
