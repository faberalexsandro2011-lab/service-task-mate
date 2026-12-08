# Inventário do banco SaaS de testes

Data da leitura: 2026-12-08  
Projeto: Supabase de testes `nkkawojpnjdlwqmxlsto`  
Branch de aplicação: `feat/central-os-saas-unificacao`

> Este documento registra uma leitura do estado atual. Não é uma migration SQL, não deve ser executado e não representa uma autorização para alterar produção.

## Resumo estrutural

- 29 tabelas no schema `public`.
- RLS habilitado nas 29 tabelas; nenhuma tabela pública encontrada com RLS desabilitado.
- 24 migrations registradas em `supabase_migrations.schema_migrations`.
- 73 arquivos de migration na branch consultada.
- 14 migrations registradas no banco não possuem arquivo correspondente na branch atual.
- A diferença não deve ser corrigida copiando migrations operacionais indiscriminadamente nem inserindo versões falsas no histórico.

## Tabelas observadas

### Plataforma e SaaS
`platform_admins`, `empresas`, `empresa_membros`, `unidades`, `usuarios_unidades`, `planos`, `assinaturas`, `auditoria_plataforma`, `instancias`, `eventos_provisionamento`, `dispositivos_acesso`, `sessoes_dispositivo_ativas`, `platform_admin_sessoes_dispositivo`.

### Operação Central OS / frota / transporte
`ordens_servico`, `historico_edicoes`, `pecas_catalogo`, `estoque_movimentacoes`, `frotas`, `componentes_frota`, `instalacoes_frota`, `movimentacoes_componentes_frota`, `transferencias_componentes_frota`, `central_frota_auditoria`, `central_maps_files`, `ct_dispositivos`, `ct_motoristas`, `ct_viagens`, `ct_viagem_equipamentos`, `ct_viagem_eventos`.

## Pontos de segurança que exigem revisão

O Security Advisor reportou:

1. Cinco tabelas com RLS ativo e sem políticas:
   - `central_frota_auditoria`
   - `ct_viagem_equipamentos`
   - `ct_viagem_eventos`
   - `platform_admin_sessoes_dispositivo`
   - `platform_admins`

   A ausência de políticas normalmente nega acesso direto via RLS. Para `platform_admins` e `platform_admin_sessoes_dispositivo`, isso pode ser deliberado, pois a aplicação utiliza funções SECURITY DEFINER para operações controladas. As tabelas de eventos também precisam ser verificadas contra o fluxo de escrita do backend.

2. Quatro funções SECURITY DEFINER expostas para execução por usuários autenticados:
   - `public.is_platform_admin()`
   - `public.registrar_dispositivo_acesso(text,text,text)`
   - `public.registrar_sessao_dispositivo(text)`
   - `public.verificar_sessao_dispositivo(text)`

   As três funções de dispositivo validam o usuário autenticado, o identificador do dispositivo e o vínculo com empresa; a função de administrador verifica a tabela de administradores. Não revogar permissões sem antes confirmar os chamadores no código da aplicação. A função privada `private.saas_is_platform_admin()` também existe e é usada pelas políticas RLS.

3. A proteção de senhas comprometidas do Supabase Auth aparece desabilitada. É uma configuração do Auth, não uma migration SQL comum.

## Alertas de desempenho

- O Advisor identificou 53 chaves estrangeiras sem índice de cobertura.
- Identificou 15 índices sem uso observado no período de estatísticas disponível. Não remover índices apenas por esse alerta; o ambiente de testes pode ter pouco tráfego.
- Identificou 5 situações de políticas permissivas múltiplas para SELECT. Revisar apenas após avaliar equivalência lógica e impacto de acesso.

## Histórico de migrations

As 14 versões registradas no banco sem arquivo correspondente na branch são:

```text
20261203205517_central_os_saas_core_security
20261203205551_move_admin_check_to_private_schema
20261203205608_optimize_platform_admin_rls_check
20261203205646_saas_admin_and_provisioning_functions
20261205231033_saas_device_access_and_admin_sessions
20261205235512_add_platform_admin_identity_check
20261206145130_secure_platform_company_create_rpc
20261206145538_allow_platform_admin_company_audit_insert
20261206145555_align_company_rls_with_email_password_admin
20261206145912_grant_platform_admin_helper_to_authenticated
20261206154821_corrigir_admin_plataforma_sem_mfa
20261206182845_add_actor_to_provisioning_events
20261206183915_ensure_provisioning_event_actor
20261206184337_add_actor_email_to_platform_audit
```

A migration `20261208005324_restrict_internal_audit_trigger_functions` já está sincronizada entre o banco de testes e a branch.

## Próximas etapas seguras

1. Obter um dump completo e reproduzível do schema atual do projeto de testes, incluindo funções, triggers, policies, grants, índices, constraints e extensões.
2. Separar explicitamente os objetos SaaS dos objetos operacionais que também existem nesse banco.
3. Comparar o dump com os arquivos de migration existentes e recuperar o máximo possível do histórico original.
4. Montar uma baseline para um banco novo e vazio, em ambiente descartável, e testar a reconstrução antes de qualquer sincronização do banco de testes.
5. Não executar a baseline no banco de testes atual e não tocar no Supabase operacional/produção sem autorização expressa.

## Limitações desta leitura

O inventário foi obtido por consultas de catálogo e pelos Advisors. Não substitui um dump SQL integral nem valida todos os caminhos de execução da aplicação. Nenhuma tabela, dado, política, função ou configuração foi alterada durante esta leitura.
