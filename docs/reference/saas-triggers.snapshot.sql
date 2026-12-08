-- REFERENCE SNAPSHOT ONLY — NOT A COMPLETE OR EXECUTABLE BASELINE.
-- Captured from Supabase SaaS TEST project nkkawojpnjdlwqmxlsto on 2026-12-08.
-- Non-internal triggers currently attached to public/storage tables.
-- Referenced trigger functions and tables must exist before applying.
-- Does not include function bodies, which are captured separately.

-- public.assinaturas
CREATE TRIGGER trg_auditoria_assinaturas_insert_update AFTER INSERT OR UPDATE ON assinaturas FOR EACH ROW EXECUTE FUNCTION saas_auditar_mutacao_plataforma();

-- public.auditoria_plataforma
CREATE TRIGGER trg_auditoria_plataforma_no_update_delete BEFORE DELETE OR UPDATE ON auditoria_plataforma FOR EACH ROW EXECUTE FUNCTION saas_bloquear_mutacao_auditoria();

-- public.auditoria_plataforma
CREATE TRIGGER trg_saas_auditoria_preencher_email_ator BEFORE INSERT ON auditoria_plataforma FOR EACH ROW EXECUTE FUNCTION saas_auditoria_preencher_email_ator();

-- public.empresas
CREATE TRIGGER trg_auditoria_empresas_update AFTER UPDATE ON empresas FOR EACH ROW EXECUTE FUNCTION saas_auditar_mutacao_plataforma();

-- public.eventos_provisionamento
CREATE TRIGGER trg_set_provisioning_event_actor BEFORE INSERT ON eventos_provisionamento FOR EACH ROW EXECUTE FUNCTION set_provisioning_event_actor();

-- public.planos
CREATE TRIGGER trg_auditoria_planos_insert_update AFTER INSERT OR UPDATE ON planos FOR EACH ROW EXECUTE FUNCTION saas_auditar_mutacao_plataforma();

-- storage.buckets
CREATE TRIGGER enforce_bucket_name_length_trigger BEFORE INSERT OR UPDATE OF name ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_bucket_name_length();

-- storage.buckets
CREATE TRIGGER enforce_versioning_status_transition BEFORE UPDATE OF versioning_status ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_versioning_status_transition();

-- storage.buckets
CREATE TRIGGER protect_active_lifecycle_states BEFORE DELETE ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.protect_active_lifecycle_states();

-- storage.buckets
CREATE TRIGGER protect_bucket_control_insert BEFORE INSERT ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.protect_bucket_control_columns('service_role');

-- storage.buckets
CREATE TRIGGER protect_bucket_control_update BEFORE UPDATE OF lifecycle_configuration, lifecycle_configuration_generation ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.protect_bucket_control_columns();

-- storage.buckets
CREATE TRIGGER protect_bucket_control_update_role AFTER UPDATE OF lifecycle_configuration, lifecycle_configuration_generation ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_bucket_lifecycle_service_role('service_role');

-- storage.buckets
CREATE TRIGGER protect_buckets_delete BEFORE DELETE ON storage.buckets FOR EACH STATEMENT EXECUTE FUNCTION storage.protect_delete();

-- storage.buckets
CREATE TRIGGER wake_lifecycle_on_policy_write AFTER INSERT OR UPDATE OF lifecycle_configuration_generation ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.wake_lifecycle_state();

-- storage.buckets
CREATE TRIGGER wake_lifecycle_on_versioning_enable AFTER UPDATE OF versioning_status ON storage.buckets FOR EACH ROW WHEN (new.lifecycle_configuration IS NOT NULL) EXECUTE FUNCTION storage.wake_lifecycle_state();

-- storage.objects
CREATE TRIGGER protect_objects_delete BEFORE DELETE ON storage.objects FOR EACH STATEMENT EXECUTE FUNCTION storage.protect_delete();

-- storage.objects
CREATE TRIGGER update_objects_updated_at BEFORE UPDATE ON storage.objects FOR EACH ROW EXECUTE FUNCTION storage.update_updated_at_column();
