-- Keep nullable operational references nullable without ever nulling tenant identity.
ALTER TABLE public.ordens_servico
  DROP CONSTRAINT ordens_servico_os_vinculada_empresa_fkey,
  ADD CONSTRAINT ordens_servico_os_vinculada_empresa_fkey
    FOREIGN KEY (os_vinculada_id,empresa_id)
    REFERENCES public.ordens_servico(id,empresa_id)
    ON DELETE SET NULL (os_vinculada_id);

ALTER TABLE public.estoque_movimentacoes
  DROP CONSTRAINT estoque_movimentacoes_os_empresa_fkey,
  ADD CONSTRAINT estoque_movimentacoes_os_empresa_fkey
    FOREIGN KEY (os_id,empresa_id)
    REFERENCES public.ordens_servico(id,empresa_id)
    ON DELETE SET NULL (os_id);

ALTER TABLE public.ct_viagem_equipamentos
  DROP CONSTRAINT ct_viagem_equipamentos_frota_empresa_fkey,
  ADD CONSTRAINT ct_viagem_equipamentos_frota_empresa_fkey
    FOREIGN KEY (frota_item_id,empresa_id)
    REFERENCES public.frotas(id,empresa_id)
    ON DELETE SET NULL (frota_item_id);

ALTER TABLE public.usuarios_unidades
  DROP CONSTRAINT usuarios_unidades_perfil_check,
  ADD CONSTRAINT usuarios_unidades_perfil_check
    CHECK (perfil IN ('admin_unidade','gestor','gestor_os','tecnico','visualizador'));

COMMENT ON CONSTRAINT usuarios_unidades_perfil_check ON public.usuarios_unidades IS
  'Papéis operacionais por unidade; privilégios globais pertencem a empresa_membros, nunca a unidade nula.';
