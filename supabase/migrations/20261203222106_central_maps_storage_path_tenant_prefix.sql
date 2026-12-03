
ALTER TABLE public.central_maps_files
  ADD CONSTRAINT central_maps_files_empresa_path_prefix_check
  CHECK (storage_path LIKE empresa_id::text || '/%');
COMMENT ON CONSTRAINT central_maps_files_empresa_path_prefix_check ON public.central_maps_files IS
  'Todos os objetos de mapa começam com o UUID da empresa para isolamento no Storage.';
