-- REFERENCE SNAPSHOT ONLY — NOT A COMPLETE OR EXECUTABLE BASELINE.
-- Captured from Supabase SaaS TEST project nkkawojpnjdlwqmxlsto on 2026-12-08.
-- Index definitions currently present in public and storage schemas.
-- Primary/unique constraint indexes are included; avoid duplicating them when
-- reconstructing CREATE TABLE constraints in a clean database.

-- public.assinaturas
CREATE INDEX assinaturas_empresa_id_idx ON public.assinaturas USING btree (empresa_id);

-- public.assinaturas
CREATE UNIQUE INDEX assinaturas_pkey ON public.assinaturas USING btree (id);

-- public.assinaturas
CREATE INDEX assinaturas_plano_id_idx ON public.assinaturas USING btree (plano_id);

-- public.assinaturas
CREATE UNIQUE INDEX ux_assinaturas_empresa_trial_ativa ON public.assinaturas USING btree (empresa_id) WHERE (status = ANY (ARRAY['trial'::text, 'ativa'::text]));

-- public.auditoria_plataforma
CREATE INDEX auditoria_plataforma_entidade_idx ON public.auditoria_plataforma USING btree (entidade_tipo, entidade_id);

-- public.auditoria_plataforma
CREATE INDEX auditoria_plataforma_ocorrido_em_idx ON public.auditoria_plataforma USING btree (ocorrido_em DESC);

-- public.auditoria_plataforma
CREATE UNIQUE INDEX auditoria_plataforma_pkey ON public.auditoria_plataforma USING btree (id);

-- public.central_frota_auditoria
CREATE UNIQUE INDEX central_frota_auditoria_pkey ON public.central_frota_auditoria USING btree (id);

-- public.central_maps_files
CREATE UNIQUE INDEX central_maps_files_empresa_map_version_unique ON public.central_maps_files USING btree (empresa_id, map_key, version);

-- public.central_maps_files
CREATE UNIQUE INDEX central_maps_files_empresa_storage_path_unique ON public.central_maps_files USING btree (empresa_id, storage_path);

-- public.central_maps_files
CREATE UNIQUE INDEX central_maps_files_pkey ON public.central_maps_files USING btree (id);

-- public.componentes_frota
CREATE INDEX componentes_frota_empresa_unidade_status_idx ON public.componentes_frota USING btree (empresa_id, unidade_id, status);

-- public.componentes_frota
CREATE UNIQUE INDEX componentes_frota_id_empresa_unique ON public.componentes_frota USING btree (id, empresa_id);

-- public.componentes_frota
CREATE UNIQUE INDEX componentes_frota_pkey ON public.componentes_frota USING btree (id);

-- public.componentes_frota
CREATE UNIQUE INDEX componentes_frota_serie_empresa_unique ON public.componentes_frota USING btree (empresa_id, numero_serie);

-- public.ct_dispositivos
CREATE UNIQUE INDEX ct_dispositivos_id_empresa_unique ON public.ct_dispositivos USING btree (id, empresa_id);

-- public.ct_dispositivos
CREATE UNIQUE INDEX ct_dispositivos_pkey ON public.ct_dispositivos USING btree (id);

-- public.ct_dispositivos
CREATE UNIQUE INDEX ct_dispositivos_token_hash_key ON public.ct_dispositivos USING btree (token_hash);

-- public.ct_motoristas
CREATE UNIQUE INDEX ct_motoristas_id_empresa_unique ON public.ct_motoristas USING btree (id, empresa_id);

-- public.ct_motoristas
CREATE UNIQUE INDEX ct_motoristas_pkey ON public.ct_motoristas USING btree (id);

-- public.ct_motoristas
CREATE UNIQUE INDEX ct_motoristas_unidade_matricula_empresa_unique ON public.ct_motoristas USING btree (unidade_id, matricula, empresa_id);

-- public.ct_viagem_equipamentos
CREATE UNIQUE INDEX ct_viagem_equipamentos_local_empresa_unique ON public.ct_viagem_equipamentos USING btree (viagem_id, local_id, empresa_id);

-- public.ct_viagem_equipamentos
CREATE UNIQUE INDEX ct_viagem_equipamentos_pkey ON public.ct_viagem_equipamentos USING btree (id);

-- public.ct_viagem_eventos
CREATE UNIQUE INDEX ct_viagem_eventos_local_empresa_unique ON public.ct_viagem_eventos USING btree (viagem_id, local_id, empresa_id);

-- public.ct_viagem_eventos
CREATE UNIQUE INDEX ct_viagem_eventos_pkey ON public.ct_viagem_eventos USING btree (id);

-- public.ct_viagens
CREATE UNIQUE INDEX ct_viagens_dispositivo_trip_empresa_unique ON public.ct_viagens USING btree (dispositivo_id, trip_uuid, empresa_id);

-- public.ct_viagens
CREATE INDEX ct_viagens_empresa_unidade_started_idx ON public.ct_viagens USING btree (empresa_id, unidade_id, started_at DESC);

-- public.ct_viagens
CREATE UNIQUE INDEX ct_viagens_id_empresa_unique ON public.ct_viagens USING btree (id, empresa_id);

-- public.ct_viagens
CREATE UNIQUE INDEX ct_viagens_pkey ON public.ct_viagens USING btree (id);

-- public.dispositivos_acesso
CREATE UNIQUE INDEX dispositivos_acesso_empresa_user_device_unique ON public.dispositivos_acesso USING btree (empresa_id, user_id, device_id);

-- public.dispositivos_acesso
CREATE UNIQUE INDEX dispositivos_acesso_pkey ON public.dispositivos_acesso USING btree (id);

-- public.empresa_membros
CREATE UNIQUE INDEX empresa_membros_pkey ON public.empresa_membros USING btree (empresa_id, user_id);

-- public.empresa_membros
CREATE INDEX empresa_membros_user_ativo_idx ON public.empresa_membros USING btree (user_id, ativo);

-- public.empresas
CREATE UNIQUE INDEX empresas_pkey ON public.empresas USING btree (id);

-- public.empresas
CREATE UNIQUE INDEX empresas_slug_key ON public.empresas USING btree (slug);

-- public.estoque_movimentacoes
CREATE INDEX estoque_movimentacoes_empresa_unidade_created_idx ON public.estoque_movimentacoes USING btree (empresa_id, unidade_id, created_at DESC);

-- public.estoque_movimentacoes
CREATE UNIQUE INDEX estoque_movimentacoes_pkey ON public.estoque_movimentacoes USING btree (id);

-- public.eventos_provisionamento
CREATE INDEX eventos_provisionamento_empresa_id_idx ON public.eventos_provisionamento USING btree (empresa_id);

-- public.eventos_provisionamento
CREATE UNIQUE INDEX eventos_provisionamento_idempotency_key_key ON public.eventos_provisionamento USING btree (idempotency_key);

-- public.eventos_provisionamento
CREATE INDEX eventos_provisionamento_instancia_id_idx ON public.eventos_provisionamento USING btree (instancia_id);

-- public.eventos_provisionamento
CREATE UNIQUE INDEX eventos_provisionamento_pkey ON public.eventos_provisionamento USING btree (id);

-- public.frotas
CREATE INDEX frotas_empresa_unidade_idx ON public.frotas USING btree (empresa_id, unidade_id);

-- public.frotas
CREATE UNIQUE INDEX frotas_id_empresa_unique ON public.frotas USING btree (id, empresa_id);

-- public.frotas
CREATE UNIQUE INDEX frotas_pkey ON public.frotas USING btree (id);

-- public.frotas
CREATE UNIQUE INDEX frotas_qr_publico_token_unique ON public.frotas USING btree (qr_publico_token);

-- public.frotas
CREATE UNIQUE INDEX frotas_unidade_numero_empresa_unique ON public.frotas USING btree (unidade_id, numero, empresa_id);

-- public.historico_edicoes
CREATE UNIQUE INDEX historico_edicoes_pkey ON public.historico_edicoes USING btree (id);

-- public.instalacoes_frota
CREATE INDEX instalacoes_frota_empresa_frota_idx ON public.instalacoes_frota USING btree (empresa_id, frota_id, retirado_em);

-- public.instalacoes_frota
CREATE UNIQUE INDEX instalacoes_frota_id_empresa_unique ON public.instalacoes_frota USING btree (id, empresa_id);

-- public.instalacoes_frota
CREATE UNIQUE INDEX instalacoes_frota_pkey ON public.instalacoes_frota USING btree (id);

-- public.instancias
CREATE INDEX instancias_empresa_id_idx ON public.instancias USING btree (empresa_id);

-- public.instancias
CREATE UNIQUE INDEX instancias_pkey ON public.instancias USING btree (id);

-- public.instancias
CREATE UNIQUE INDEX instancias_project_ref_key ON public.instancias USING btree (project_ref);

-- public.movimentacoes_componentes_frota
CREATE UNIQUE INDEX movimentacoes_componentes_frota_pkey ON public.movimentacoes_componentes_frota USING btree (id);

-- public.ordens_servico
CREATE INDEX ordens_servico_empresa_tecnico_idx ON public.ordens_servico USING btree (empresa_id, tecnico_id, status);

-- public.ordens_servico
CREATE INDEX ordens_servico_empresa_unidade_created_idx ON public.ordens_servico USING btree (empresa_id, unidade_id, created_at DESC);

-- public.ordens_servico
CREATE UNIQUE INDEX ordens_servico_id_empresa_unique ON public.ordens_servico USING btree (id, empresa_id);

-- public.ordens_servico
CREATE UNIQUE INDEX ordens_servico_pkey ON public.ordens_servico USING btree (id);

-- public.pecas_catalogo
CREATE INDEX pecas_catalogo_empresa_unidade_idx ON public.pecas_catalogo USING btree (empresa_id, unidade_id, ativo);

-- public.pecas_catalogo
CREATE UNIQUE INDEX pecas_catalogo_id_empresa_unique ON public.pecas_catalogo USING btree (id, empresa_id);

-- public.pecas_catalogo
CREATE UNIQUE INDEX pecas_catalogo_pkey ON public.pecas_catalogo USING btree (id);

-- public.pecas_catalogo
CREATE UNIQUE INDEX pecas_catalogo_unidade_nome_empresa_unique ON public.pecas_catalogo USING btree (unidade_id, nome, empresa_id);

-- public.planos
CREATE UNIQUE INDEX planos_codigo_key ON public.planos USING btree (codigo);

-- public.planos
CREATE UNIQUE INDEX planos_pkey ON public.planos USING btree (id);

-- public.platform_admin_sessoes_dispositivo
CREATE UNIQUE INDEX platform_admin_sessoes_dispositivo_pkey ON public.platform_admin_sessoes_dispositivo USING btree (user_id);

-- public.platform_admins
CREATE UNIQUE INDEX platform_admins_pkey ON public.platform_admins USING btree (user_id);

-- public.sessoes_dispositivo_ativas
CREATE UNIQUE INDEX sessoes_dispositivo_ativas_pkey ON public.sessoes_dispositivo_ativas USING btree (empresa_id, user_id);

-- public.transferencias_componentes_frota
CREATE UNIQUE INDEX transferencias_componentes_frota_pkey ON public.transferencias_componentes_frota USING btree (id);

-- public.transferencias_componentes_frota
CREATE INDEX transferencias_frota_empresa_status_idx ON public.transferencias_componentes_frota USING btree (empresa_id, status);

-- public.unidades
CREATE UNIQUE INDEX unidades_empresa_codigo_unique ON public.unidades USING btree (empresa_id, codigo);

-- public.unidades
CREATE UNIQUE INDEX unidades_id_empresa_unique ON public.unidades USING btree (id, empresa_id);

-- public.unidades
CREATE UNIQUE INDEX unidades_pkey ON public.unidades USING btree (id);

-- public.usuarios_unidades
CREATE INDEX usuarios_unidades_empresa_user_idx ON public.usuarios_unidades USING btree (empresa_id, user_id, ativo);

-- public.usuarios_unidades
CREATE UNIQUE INDEX usuarios_unidades_pkey ON public.usuarios_unidades USING btree (user_id, unidade_id);

-- public.usuarios_unidades
CREATE INDEX usuarios_unidades_unidade_ativo_idx ON public.usuarios_unidades USING btree (unidade_id, ativo);

-- storage.bucket_lifecycle_states
CREATE INDEX bucket_lifecycle_states_due_idx ON storage.bucket_lifecycle_states USING btree (next_run_at, bucket_id) WHERE (next_run_at IS NOT NULL);

-- storage.bucket_lifecycle_states
CREATE UNIQUE INDEX bucket_lifecycle_states_pkey ON storage.bucket_lifecycle_states USING btree (bucket_id);

-- storage.buckets
CREATE UNIQUE INDEX bname ON storage.buckets USING btree (name);

-- storage.buckets
CREATE UNIQUE INDEX buckets_pkey ON storage.buckets USING btree (id);

-- storage.buckets_analytics
CREATE UNIQUE INDEX buckets_analytics_pkey ON storage.buckets_analytics USING btree (id);

-- storage.buckets_analytics
CREATE UNIQUE INDEX buckets_analytics_unique_name_idx ON storage.buckets_analytics USING btree (name) WHERE (deleted_at IS NULL);

-- storage.buckets_vectors
CREATE UNIQUE INDEX buckets_vectors_pkey ON storage.buckets_vectors USING btree (id);

-- storage.lifecycle_abandoned_artifacts
CREATE INDEX lifecycle_abandoned_artifacts_attempted_at_idx ON storage.lifecycle_abandoned_artifacts USING btree (attempted_at);

-- storage.lifecycle_abandoned_artifacts
CREATE UNIQUE INDEX lifecycle_abandoned_artifacts_pkey ON storage.lifecycle_abandoned_artifacts USING btree (bucket_id, key);

-- storage.migrations
CREATE UNIQUE INDEX migrations_name_key ON storage.migrations USING btree (name);

-- storage.migrations
CREATE UNIQUE INDEX migrations_pkey ON storage.migrations USING btree (id);

-- storage.objects
CREATE INDEX idx_objects_bucket_id_name ON storage.objects USING btree (bucket_id, name COLLATE "C");

-- storage.objects
CREATE INDEX idx_objects_bucket_id_name_lower ON storage.objects USING btree (bucket_id, lower(name) COLLATE "C");

-- storage.objects
CREATE UNIQUE INDEX idx_objects_current_version ON storage.objects USING btree (bucket_id, name COLLATE "C") WHERE (archived_at IS NULL);

-- storage.objects
CREATE INDEX idx_objects_delete_markers ON storage.objects USING btree (bucket_id, name COLLATE "C") WHERE is_delete_marker;

-- storage.objects
CREATE UNIQUE INDEX idx_objects_null_version ON storage.objects USING btree (bucket_id, name COLLATE "C") WHERE (NOT is_versioned);

-- storage.objects
CREATE INDEX name_prefix_search ON storage.objects USING btree (name text_pattern_ops);

-- storage.objects
CREATE INDEX objects_archived_due_idx ON storage.objects USING btree (bucket_id, archived_at, name COLLATE "C") INCLUDE (id, version, is_delete_marker) WHERE (archived_at IS NOT NULL);

-- storage.objects
CREATE UNIQUE INDEX objects_archived_order_uq ON storage.objects USING btree (bucket_id, name COLLATE "C", archived_at) WHERE (archived_at IS NOT NULL);

-- storage.objects
CREATE UNIQUE INDEX objects_bucket_id_name_version_key ON storage.objects USING btree (bucket_id, name COLLATE "C", version) NULLS NOT DISTINCT;

-- storage.objects
CREATE UNIQUE INDEX objects_pkey ON storage.objects USING btree (id);

-- storage.s3_multipart_uploads
CREATE INDEX idx_multipart_uploads_list ON storage.s3_multipart_uploads USING btree (bucket_id, key, created_at);

-- storage.s3_multipart_uploads
CREATE UNIQUE INDEX s3_multipart_uploads_pkey ON storage.s3_multipart_uploads USING btree (id);

-- storage.s3_multipart_uploads_parts
CREATE INDEX idx_multipart_uploads_parts_upload_part ON storage.s3_multipart_uploads_parts USING btree (upload_id, part_number);

-- storage.s3_multipart_uploads_parts
CREATE UNIQUE INDEX s3_multipart_uploads_parts_pkey ON storage.s3_multipart_uploads_parts USING btree (id);

-- storage.vector_indexes
CREATE UNIQUE INDEX vector_indexes_name_bucket_id_idx ON storage.vector_indexes USING btree (name, bucket_id);

-- storage.vector_indexes
CREATE UNIQUE INDEX vector_indexes_pkey ON storage.vector_indexes USING btree (id);
