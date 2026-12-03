
CREATE OR REPLACE FUNCTION private.saas_user_can_read_unit(
  p_empresa_id uuid,
  p_unidade_id uuid
) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public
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
$function$;
REVOKE ALL ON FUNCTION private.saas_user_can_read_unit(uuid,uuid) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION private.saas_user_can_read_unit(uuid,uuid) TO authenticated;

DROP POLICY IF EXISTS unidades_membro_visualiza_unidades ON public.unidades;
CREATE POLICY unidades_membro_visualiza_unidades ON public.unidades
  FOR SELECT TO authenticated
  USING (private.saas_user_can_read_unit(empresa_id,id));

DROP POLICY IF EXISTS pecas_empresa_leitura ON public.pecas_catalogo;
CREATE POLICY pecas_empresa_leitura ON public.pecas_catalogo
  FOR SELECT TO authenticated
  USING (private.saas_user_can_read_unit(empresa_id,unidade_id));

DROP POLICY IF EXISTS estoque_mov_empresa_leitura ON public.estoque_movimentacoes;
CREATE POLICY estoque_mov_empresa_leitura ON public.estoque_movimentacoes
  FOR SELECT TO authenticated
  USING (private.saas_user_can_read_unit(empresa_id,unidade_id));

DROP POLICY IF EXISTS frotas_empresa_leitura ON public.frotas;
CREATE POLICY frotas_empresa_leitura ON public.frotas
  FOR SELECT TO authenticated
  USING (private.saas_user_can_read_unit(empresa_id,unidade_id));

DROP POLICY IF EXISTS componentes_empresa_leitura ON public.componentes_frota;
CREATE POLICY componentes_empresa_leitura ON public.componentes_frota
  FOR SELECT TO authenticated
  USING (private.saas_user_can_read_unit(empresa_id,unidade_id));

DROP POLICY IF EXISTS instalacoes_empresa_leitura ON public.instalacoes_frota;
CREATE POLICY instalacoes_empresa_leitura ON public.instalacoes_frota
  FOR SELECT TO authenticated
  USING (private.saas_user_can_read_unit(empresa_id,unidade_id));

DROP POLICY IF EXISTS movimentacoes_componentes_empresa_leitura ON public.movimentacoes_componentes_frota;
CREATE POLICY movimentacoes_componentes_empresa_leitura ON public.movimentacoes_componentes_frota
  FOR SELECT TO authenticated
  USING (private.saas_user_can_read_unit(empresa_id,unidade_id));

DROP POLICY IF EXISTS ct_motoristas_empresa_leitura ON public.ct_motoristas;
CREATE POLICY ct_motoristas_empresa_leitura ON public.ct_motoristas
  FOR SELECT TO authenticated
  USING (private.saas_user_can_read_unit(empresa_id,unidade_id));

DROP POLICY IF EXISTS ct_viagens_empresa_leitura ON public.ct_viagens;
CREATE POLICY ct_viagens_empresa_leitura ON public.ct_viagens
  FOR SELECT TO authenticated
  USING (private.saas_user_can_read_unit(empresa_id,unidade_id));
