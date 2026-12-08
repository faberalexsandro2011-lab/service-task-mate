-- Restrict direct invocation of internal trigger functions.
-- PostgreSQL executes trigger functions through their attached triggers;
-- application roles do not need EXECUTE privileges to cause those triggers to fire.
revoke all on function public.saas_auditoria_preencher_email_ator() from public, anon, authenticated, service_role;
revoke all on function public.set_provisioning_event_actor() from public, anon, authenticated, service_role;
