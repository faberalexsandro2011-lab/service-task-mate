CREATE OR REPLACE FUNCTION public.saas_admin_vincular_membro_empresa(
  p_empresa_id uuid,
  p_user_id uuid,
  p_papel_empresa text,
  p_ator_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
SET search_path = pg_catalog, public
AS $function$
DECLARE
  v_ativo boolean;
BEGIN
  IF p_ator_id IS NULL OR NOT private.saas_is_platform_admin_user(p_ator_id) THEN
    RAISE EXCEPTION 'Administrador da plataforma inválido.' USING errcode = '42501';
  END IF;

  IF p_empresa_id IS NULL OR p_user_id IS NULL
     OR p_papel_empresa NOT IN ('proprietario', 'admin', 'gestor', 'membro') THEN
    RAISE EXCEPTION 'Dados do vínculo inválidos.' USING errcode = '22023';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.empresas e WHERE e.id = p_empresa_id) THEN
    RAISE EXCEPTION 'Empresa não encontrada.' USING errcode = '23503';
  END IF;

  INSERT INTO public.empresa_membros (empresa_id, user_id, papel_empresa, ativo)
  VALUES (p_empresa_id, p_user_id, p_papel_empresa, true)
  ON CONFLICT (empresa_id, user_id)
  DO UPDATE SET
    papel_empresa = EXCLUDED.papel_empresa,
    ativo = true,
    updated_at = now();

  INSERT INTO public.auditoria_plataforma
    (ator_id, acao, entidade_tipo, entidade_id, resultado, metadados_minimos)
  VALUES
    (p_ator_id, 'vincular_membro_empresa', 'empresa_membro', p_user_id,
     'sucesso', jsonb_build_object(
       'empresa_id', p_empresa_id,
       'papel_empresa', p_papel_empresa
     ));

  SELECT em.ativo INTO v_ativo
  FROM public.empresa_membros em
  WHERE em.empresa_id = p_empresa_id AND em.user_id = p_user_id;

  RETURN jsonb_build_object(
    'ok', true,
    'empresa_id', p_empresa_id,
    'user_id', p_user_id,
    'papel_empresa', p_papel_empresa,
    'ativo', v_ativo
  );
END;
$function$;

REVOKE ALL ON FUNCTION public.saas_admin_vincular_membro_empresa(uuid, uuid, text, uuid)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.saas_admin_vincular_membro_empresa(uuid, uuid, text, uuid)
  TO service_role;
