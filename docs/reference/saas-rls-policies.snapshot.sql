-- REFERENCE SNAPSHOT ONLY — NOT A COMPLETE OR EXECUTABLE BASELINE.
-- Captured from Supabase SaaS TEST project nkkawojpnjdlwqmxlsto on 2026-12-08.
-- Current RLS policies in public and storage schemas.
-- Apply only after the referenced tables/functions exist; review in a disposable
-- project. This file does not enable RLS, grant table privileges, or create roles.

CREATE POLICY "saas_admin_insert_assinaturas" ON public.assinaturas AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (( SELECT private.saas_is_platform_admin() AS saas_is_platform_admin));

CREATE POLICY "saas_admin_select_assinaturas" ON public.assinaturas AS PERMISSIVE FOR SELECT TO "authenticated" USING (( SELECT private.saas_is_platform_admin() AS saas_is_platform_admin));

CREATE POLICY "saas_admin_update_assinaturas" ON public.assinaturas AS PERMISSIVE FOR UPDATE TO "authenticated" USING (( SELECT private.saas_is_platform_admin() AS saas_is_platform_admin)) WITH CHECK (( SELECT private.saas_is_platform_admin() AS saas_is_platform_admin));

CREATE POLICY "saas_admin_insert_auditoria_plataforma" ON public.auditoria_plataforma AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((ator_id = ( SELECT auth.uid() AS uid)) AND private.saas_is_platform_admin_user(( SELECT auth.uid() AS uid))));

CREATE POLICY "saas_admin_select_auditoria_plataforma" ON public.auditoria_plataforma AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.saas_is_platform_admin());

CREATE POLICY "mapas_empresa_gestao" ON public.central_maps_files AS PERMISSIVE FOR ALL TO "authenticated" USING (private.saas_user_can_manage_company(empresa_id)) WITH CHECK (private.saas_user_can_manage_company(empresa_id));

CREATE POLICY "mapas_empresa_leitura" ON public.central_maps_files AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.saas_user_is_company_member(empresa_id));

CREATE POLICY "componentes_empresa_atualizacao" ON public.componentes_frota AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.saas_user_can_manage_fleet(empresa_id, unidade_id)) WITH CHECK (private.saas_user_can_manage_fleet(empresa_id, unidade_id));

CREATE POLICY "componentes_empresa_insercao" ON public.componentes_frota AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((criado_por = ( SELECT auth.uid() AS uid)) AND private.saas_user_can_manage_fleet(empresa_id, unidade_id)));

CREATE POLICY "componentes_empresa_leitura" ON public.componentes_frota AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.saas_user_can_read_unit(empresa_id, unidade_id));

CREATE POLICY "ct_dispositivos_empresa_gestao" ON public.ct_dispositivos AS PERMISSIVE FOR ALL TO "authenticated" USING (private.saas_user_can_manage_stock(empresa_id, unidade_id)) WITH CHECK (private.saas_user_can_manage_stock(empresa_id, unidade_id));

CREATE POLICY "ct_motoristas_empresa_gestao" ON public.ct_motoristas AS PERMISSIVE FOR ALL TO "authenticated" USING (private.saas_user_can_manage_stock(empresa_id, unidade_id)) WITH CHECK (private.saas_user_can_manage_stock(empresa_id, unidade_id));

CREATE POLICY "ct_motoristas_empresa_leitura" ON public.ct_motoristas AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.saas_user_can_read_unit(empresa_id, unidade_id));

CREATE POLICY "ct_viagens_empresa_leitura" ON public.ct_viagens AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.saas_user_can_read_unit(empresa_id, unidade_id));

CREATE POLICY "dispositivos_acesso_admin_gestao" ON public.dispositivos_acesso AS PERMISSIVE FOR ALL TO "authenticated" USING (private.saas_user_is_company_admin(empresa_id)) WITH CHECK (private.saas_user_is_company_admin(empresa_id));

CREATE POLICY "dispositivos_acesso_proprio_ou_admin" ON public.dispositivos_acesso AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) OR private.saas_user_is_company_admin(empresa_id)));

CREATE POLICY "empresa_membros_visualiza_proprios_vinculos" ON public.empresa_membros AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) OR private.saas_user_is_company_admin(empresa_id)));

CREATE POLICY "empresas_membro_visualiza_propria_empresa" ON public.empresas AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.saas_user_is_company_member(id));

CREATE POLICY "saas_admin_insert_empresas" ON public.empresas AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.saas_is_platform_admin_user(( SELECT auth.uid() AS uid)));

CREATE POLICY "saas_admin_select_empresas" ON public.empresas AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.saas_is_platform_admin_user(( SELECT auth.uid() AS uid)));

CREATE POLICY "saas_admin_update_empresas" ON public.empresas AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.saas_is_platform_admin_user(( SELECT auth.uid() AS uid))) WITH CHECK (private.saas_is_platform_admin_user(( SELECT auth.uid() AS uid)));

CREATE POLICY "estoque_mov_empresa_insercao" ON public.estoque_movimentacoes AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((usuario_id = ( SELECT auth.uid() AS uid)) AND private.saas_user_can_manage_stock(empresa_id, unidade_id)));

CREATE POLICY "estoque_mov_empresa_leitura" ON public.estoque_movimentacoes AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.saas_user_can_read_unit(empresa_id, unidade_id));

CREATE POLICY "saas_admin_insert_eventos_provisionamento" ON public.eventos_provisionamento AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.saas_is_platform_admin());

CREATE POLICY "saas_admin_select_eventos_provisionamento" ON public.eventos_provisionamento AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.saas_is_platform_admin());

CREATE POLICY "frotas_empresa_atualizacao" ON public.frotas AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.saas_user_can_manage_fleet(empresa_id, unidade_id)) WITH CHECK (private.saas_user_can_manage_fleet(empresa_id, unidade_id));

CREATE POLICY "frotas_empresa_insercao" ON public.frotas AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((criado_por = ( SELECT auth.uid() AS uid)) AND private.saas_user_can_manage_fleet(empresa_id, unidade_id)));

CREATE POLICY "frotas_empresa_leitura" ON public.frotas AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.saas_user_can_read_unit(empresa_id, unidade_id));

CREATE POLICY "historico_os_empresa_leitura" ON public.historico_edicoes AS PERMISSIVE FOR SELECT TO "authenticated" USING ((EXISTS ( SELECT 1
   FROM ordens_servico os
  WHERE ((os.id = historico_edicoes.os_id) AND (os.empresa_id = historico_edicoes.empresa_id) AND private.saas_user_can_read_os(os.empresa_id, os.unidade_id, os.tecnico_id, os.tecnico_email)))));

CREATE POLICY "instalacoes_empresa_atualizacao" ON public.instalacoes_frota AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.saas_user_can_manage_fleet(empresa_id, unidade_id)) WITH CHECK (private.saas_user_can_manage_fleet(empresa_id, unidade_id));

CREATE POLICY "instalacoes_empresa_insercao" ON public.instalacoes_frota AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((instalado_por = ( SELECT auth.uid() AS uid)) AND private.saas_user_can_manage_fleet(empresa_id, unidade_id)));

CREATE POLICY "instalacoes_empresa_leitura" ON public.instalacoes_frota AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.saas_user_can_read_unit(empresa_id, unidade_id));

CREATE POLICY "saas_admin_delete_instancias" ON public.instancias AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.saas_is_platform_admin());

CREATE POLICY "saas_admin_insert_instancias" ON public.instancias AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.saas_is_platform_admin());

CREATE POLICY "saas_admin_select_instancias" ON public.instancias AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.saas_is_platform_admin());

CREATE POLICY "saas_admin_update_instancias" ON public.instancias AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.saas_is_platform_admin()) WITH CHECK (private.saas_is_platform_admin());

CREATE POLICY "movimentacoes_componentes_empresa_insercao" ON public.movimentacoes_componentes_frota AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((responsavel_id = ( SELECT auth.uid() AS uid)) AND private.saas_user_can_manage_fleet(empresa_id, unidade_id)));

CREATE POLICY "movimentacoes_componentes_empresa_leitura" ON public.movimentacoes_componentes_frota AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.saas_user_can_read_unit(empresa_id, unidade_id));

CREATE POLICY "os_empresa_criacao" ON public.ordens_servico AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.saas_user_can_create_os(empresa_id, unidade_id));

CREATE POLICY "os_empresa_exclusao_unidade" ON public.ordens_servico AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.saas_user_can_manage_unit(empresa_id, unidade_id));

CREATE POLICY "os_empresa_gestao_unidade" ON public.ordens_servico AS PERMISSIVE FOR UPDATE TO "authenticated" USING ((private.saas_user_can_manage_unit(empresa_id, unidade_id) OR (private.saas_user_has_unit_role(empresa_id, unidade_id, ARRAY['tecnico'::text]) AND ((tecnico_id = ( SELECT auth.uid() AS uid)) OR (lower(COALESCE(tecnico_email, ''::text)) = lower(COALESCE((( SELECT auth.jwt() AS jwt) ->> 'email'::text), ''::text))))))) WITH CHECK ((private.saas_user_can_manage_unit(empresa_id, unidade_id) OR (private.saas_user_has_unit_role(empresa_id, unidade_id, ARRAY['tecnico'::text]) AND ((tecnico_id = ( SELECT auth.uid() AS uid)) OR (lower(COALESCE(tecnico_email, ''::text)) = lower(COALESCE((( SELECT auth.jwt() AS jwt) ->> 'email'::text), ''::text)))))));

CREATE POLICY "os_empresa_leitura" ON public.ordens_servico AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.saas_user_can_read_os(empresa_id, unidade_id, tecnico_id, tecnico_email));

CREATE POLICY "pecas_empresa_gestao" ON public.pecas_catalogo AS PERMISSIVE FOR ALL TO "authenticated" USING (private.saas_user_can_manage_stock(empresa_id, unidade_id)) WITH CHECK (private.saas_user_can_manage_stock(empresa_id, unidade_id));

CREATE POLICY "pecas_empresa_leitura" ON public.pecas_catalogo AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.saas_user_can_read_unit(empresa_id, unidade_id));

CREATE POLICY "saas_admin_insert_planos" ON public.planos AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (( SELECT private.saas_is_platform_admin() AS saas_is_platform_admin));

CREATE POLICY "saas_admin_select_planos" ON public.planos AS PERMISSIVE FOR SELECT TO "authenticated" USING (( SELECT private.saas_is_platform_admin() AS saas_is_platform_admin));

CREATE POLICY "saas_admin_update_planos" ON public.planos AS PERMISSIVE FOR UPDATE TO "authenticated" USING (( SELECT private.saas_is_platform_admin() AS saas_is_platform_admin)) WITH CHECK (( SELECT private.saas_is_platform_admin() AS saas_is_platform_admin));

CREATE POLICY "sessoes_dispositivo_proprias" ON public.sessoes_dispositivo_ativas AS PERMISSIVE FOR ALL TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) AND private.saas_user_is_company_member(empresa_id))) WITH CHECK (((user_id = ( SELECT auth.uid() AS uid)) AND private.saas_user_is_company_member(empresa_id)));

CREATE POLICY "transferencias_empresa_atualizacao" ON public.transferencias_componentes_frota AS PERMISSIVE FOR UPDATE TO "authenticated" USING ((private.saas_user_can_transfer_fleet(empresa_id, unidade_origem_id) OR private.saas_user_can_transfer_fleet(empresa_id, unidade_destino_id))) WITH CHECK ((private.saas_user_can_transfer_fleet(empresa_id, unidade_origem_id) OR private.saas_user_can_transfer_fleet(empresa_id, unidade_destino_id)));

CREATE POLICY "transferencias_empresa_insercao" ON public.transferencias_componentes_frota AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((enviada_por = ( SELECT auth.uid() AS uid)) AND private.saas_user_can_transfer_fleet(empresa_id, unidade_origem_id)));

CREATE POLICY "transferencias_empresa_leitura" ON public.transferencias_componentes_frota AS PERMISSIVE FOR SELECT TO "authenticated" USING ((private.saas_user_is_company_member(empresa_id) AND (private.saas_user_can_transfer_fleet(empresa_id, unidade_origem_id) OR private.saas_user_can_transfer_fleet(empresa_id, unidade_destino_id))));

CREATE POLICY "unidades_admin_empresa_atualiza" ON public.unidades AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.saas_user_is_company_admin(empresa_id)) WITH CHECK (private.saas_user_is_company_admin(empresa_id));

CREATE POLICY "unidades_admin_empresa_exclui" ON public.unidades AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.saas_user_is_company_admin(empresa_id));

CREATE POLICY "unidades_admin_empresa_insere" ON public.unidades AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.saas_user_is_company_admin(empresa_id));

CREATE POLICY "unidades_membro_visualiza_unidades" ON public.unidades AS PERMISSIVE FOR SELECT TO "authenticated" USING (private.saas_user_can_read_unit(empresa_id, id));

CREATE POLICY "usuarios_unidades_admin_empresa_atualiza" ON public.usuarios_unidades AS PERMISSIVE FOR UPDATE TO "authenticated" USING (private.saas_user_is_company_admin(empresa_id)) WITH CHECK (private.saas_user_is_company_admin(empresa_id));

CREATE POLICY "usuarios_unidades_admin_empresa_exclui" ON public.usuarios_unidades AS PERMISSIVE FOR DELETE TO "authenticated" USING (private.saas_user_is_company_admin(empresa_id));

CREATE POLICY "usuarios_unidades_admin_empresa_insere" ON public.usuarios_unidades AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (private.saas_user_is_company_admin(empresa_id));

CREATE POLICY "usuarios_unidades_visualiza_vinculos" ON public.usuarios_unidades AS PERMISSIVE FOR SELECT TO "authenticated" USING (((user_id = ( SELECT auth.uid() AS uid)) OR private.saas_user_is_company_admin(empresa_id)));

CREATE POLICY "central_maps_storage_delete" ON storage.objects AS PERMISSIVE FOR DELETE TO "authenticated" USING (((bucket_id = 'central-maps'::text) AND
CASE
    WHEN (split_part(name, '/'::text, 1) ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'::text) THEN private.saas_user_can_manage_company((split_part(name, '/'::text, 1))::uuid)
    ELSE false
END));

CREATE POLICY "central_maps_storage_insert" ON storage.objects AS PERMISSIVE FOR INSERT TO "authenticated" WITH CHECK (((bucket_id = 'central-maps'::text) AND
CASE
    WHEN (split_part(name, '/'::text, 1) ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'::text) THEN private.saas_user_can_manage_company((split_part(name, '/'::text, 1))::uuid)
    ELSE false
END));

CREATE POLICY "central_maps_storage_read" ON storage.objects AS PERMISSIVE FOR SELECT TO "authenticated" USING (((bucket_id = 'central-maps'::text) AND (EXISTS ( SELECT 1
   FROM central_maps_files f
  WHERE ((f.storage_path = objects.name) AND private.saas_user_is_company_member(f.empresa_id))))));

CREATE POLICY "central_maps_storage_update" ON storage.objects AS PERMISSIVE FOR UPDATE TO "authenticated" USING (((bucket_id = 'central-maps'::text) AND
CASE
    WHEN (split_part(name, '/'::text, 1) ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'::text) THEN private.saas_user_can_manage_company((split_part(name, '/'::text, 1))::uuid)
    ELSE false
END)) WITH CHECK (((bucket_id = 'central-maps'::text) AND
CASE
    WHEN (split_part(name, '/'::text, 1) ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'::text) THEN private.saas_user_can_manage_company((split_part(name, '/'::text, 1))::uuid)
    ELSE false
END));
