-- Historical subscription access policy migration.
-- The following security migration upgrades these policies to require MFA AAL2.
grant select, insert, update on table public.assinaturas to authenticated;

create policy saas_admin_select_assinaturas
  on public.assinaturas for select to authenticated
  using (auth.uid() = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid);

create policy saas_admin_insert_assinaturas
  on public.assinaturas for insert to authenticated
  with check (auth.uid() = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid);

create policy saas_admin_update_assinaturas
  on public.assinaturas for update to authenticated
  using (auth.uid() = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid)
  with check (auth.uid() = 'e03a79a1-e4f3-44a1-b22c-c258463a936e'::uuid);
