
INSERT INTO storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
VALUES ('central-maps','central-maps',false,209715200,NULL)
ON CONFLICT (id) DO UPDATE SET
  name=EXCLUDED.name,
  public=false,
  file_size_limit=EXCLUDED.file_size_limit,
  allowed_mime_types=EXCLUDED.allowed_mime_types;

CREATE OR REPLACE FUNCTION private.saas_user_can_manage_company(
  p_empresa_id uuid
) RETURNS boolean
LANGUAGE sql STABLE SECURITY DEFINER
SET search_path = pg_catalog, public
AS $function$
  SELECT EXISTS (
    SELECT 1 FROM public.empresa_membros em
    WHERE em.empresa_id=p_empresa_id
      AND em.user_id=(SELECT auth.uid())
      AND em.ativo=true
      AND em.papel_empresa IN ('proprietario','admin','gestor')
  );
$function$;
REVOKE ALL ON FUNCTION private.saas_user_can_manage_company(uuid) FROM PUBLIC,anon;
GRANT EXECUTE ON FUNCTION private.saas_user_can_manage_company(uuid) TO authenticated;

DROP POLICY IF EXISTS mapas_empresa_gestao ON public.central_maps_files;
CREATE POLICY mapas_empresa_gestao ON public.central_maps_files
  FOR ALL TO authenticated
  USING (private.saas_user_can_manage_company(empresa_id))
  WITH CHECK (private.saas_user_can_manage_company(empresa_id));

DROP POLICY IF EXISTS central_maps_storage_read ON storage.objects;
CREATE POLICY central_maps_storage_read ON storage.objects
  FOR SELECT TO authenticated
  USING (
    bucket_id='central-maps'
    AND EXISTS (
      SELECT 1 FROM public.central_maps_files f
      WHERE f.storage_path=storage.objects.name
        AND private.saas_user_is_company_member(f.empresa_id)
    )
  );

DROP POLICY IF EXISTS central_maps_storage_insert ON storage.objects;
CREATE POLICY central_maps_storage_insert ON storage.objects
  FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id='central-maps'
    AND CASE
      WHEN split_part(storage.objects.name,'/',1) ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      THEN private.saas_user_can_manage_company(split_part(storage.objects.name,'/',1)::uuid)
      ELSE false
    END
  );

DROP POLICY IF EXISTS central_maps_storage_update ON storage.objects;
CREATE POLICY central_maps_storage_update ON storage.objects
  FOR UPDATE TO authenticated
  USING (
    bucket_id='central-maps'
    AND CASE
      WHEN split_part(storage.objects.name,'/',1) ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      THEN private.saas_user_can_manage_company(split_part(storage.objects.name,'/',1)::uuid)
      ELSE false
    END
  )
  WITH CHECK (
    bucket_id='central-maps'
    AND CASE
      WHEN split_part(storage.objects.name,'/',1) ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      THEN private.saas_user_can_manage_company(split_part(storage.objects.name,'/',1)::uuid)
      ELSE false
    END
  );

DROP POLICY IF EXISTS central_maps_storage_delete ON storage.objects;
CREATE POLICY central_maps_storage_delete ON storage.objects
  FOR DELETE TO authenticated
  USING (
    bucket_id='central-maps'
    AND CASE
      WHEN split_part(storage.objects.name,'/',1) ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
      THEN private.saas_user_can_manage_company(split_part(storage.objects.name,'/',1)::uuid)
      ELSE false
    END
  );

COMMENT ON POLICY central_maps_storage_insert ON storage.objects IS
  'Storage path must begin with the tenant UUID; only company owner/admin/manager can upload.';
