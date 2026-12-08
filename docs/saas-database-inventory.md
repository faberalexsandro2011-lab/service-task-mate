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
- 8 migrations SaaS/tenant estão presentes na branch: fundação de membros/unidades, RPC de vínculo, schema operacional tenant, papéis/exclusões, RLS operacional, isolamento Storage, prefixo Storage e restrição das funções internas de trigger.
- A diferença não deve ser corrigida copiando migrations operacionais indiscriminadamente nem inserindo versões falsas no histórico.

## Tabelas observadas

### Plataforma e SaaS
`platform_admins`, `empresas`, `empresa_membros`, `unidades`, `usuarios_unidades`, `planos`, `assinaturas`, `auditoria_plataforma`, `instancias`, `eventos_provisionamento`, `dispositivos_acesso`, `sessoes_dispositivo_ativas`, `platform_admin_sessoes_dispositivo`.

### Operação Central OS / frota / transporte
`ordens_servico`, `historico_edicoes`, `pecas_catalogo`, `estoque_movimentacoes`, `frotas`, `componentes_frota`, `instalacoes_frota`, `movimentacoes_componentes_frota`, `transferencias_componentes_frota`, `central_frota_auditoria`, `central_maps_files`, `ct_dispositivos`, `ct_motoristas`, `ct_viagens`, `ct_viagem_equipamentos`, `ct_viagem_eventos`.

## Segurança e autorização

O Security Advisor reportou cinco tabelas com RLS ativo e sem políticas:

- `central_frota_auditoria`
- `ct_viagem_equipamentos`
- `ct_viagem_eventos`
- `platform_admin_sessoes_dispositivo`
- `platform_admins`

A consulta ao catálogo confirmou que não há políticas nessas tabelas. A ausência de políticas nega o acesso direto por roles sujeitas a RLS. A inspeção dos fluxos indica que:
- `platform_admins` e `platform_admin_sessoes_dispositivo` são consultadas/alteradas por funções SECURITY DEFINER de sessão/admin.
- `ct_viagem_equipamentos` e `ct_viagem_eventos` foram concebidas para ingestão por endpoints confiáveis; não criar acesso direto de usuário sem mapear o fluxo.
- `central_frota_auditoria` deve permanecer sem escrita direta por usuários; validar se todas as leituras também são feitas pelo backend autorizado.

### Funções SECURITY DEFINER acessíveis a authenticated

O Advisor encontrou quatro funções RPC públicas. Inspecionamos suas definições atuais:

- `public.is_platform_admin()`: verifica `auth.uid()` contra `platform_admins`; não recebe identidade de usuário como parâmetro.
- `public.registrar_dispositivo_acesso(text,text,text)`: exige usuário autenticado, valida tamanho do identificador, consulta o vínculo ativo e respeita bloqueio do dispositivo. Usa apenas o usuário do JWT para identificar o chamador.
- `public.registrar_sessao_dispositivo(text)`: exige usuário autenticado, valida identificador e grava a sessão do próprio usuário, inclusive fluxo separado para administrador da plataforma.
- `public.verificar_sessao_dispositivo(text)`: exige usuário autenticado e verifica a sessão vinculada ao próprio usuário.

A exposição dessas quatro RPCs é aparentemente intencional para os fluxos de login e controle de dispositivo; o alerta do Advisor não significa, isoladamente, vulnerabilidade. Manter a verificação de `auth.uid()`, `search_path` fixo e validações dos parâmetros. Não revogar EXECUTE sem mapear todos os chamadores da aplicação. A função privada `private.saas_is_platform_admin()` também existe e é usada pelas políticas RLS.

A proteção de senhas comprometidas do Supabase Auth aparece desabilitada. É uma configuração do Auth, não uma migration SQL comum; avaliar sua ativação separadamente para evitar confundir a mudança com o trabalho de baseline.

## Extensões, privilégios e Storage

A leitura complementar do catálogo registrou:

- Extensões instaladas: `pg_stat_statements` 1.11, `pgcrypto` 1.3, `plpgsql` 1.0, `supabase_vault` 0.3.2 e `uuid-ossp` 1.1.
- Schemas não internos observados: `auth`, `extensions`, `graphql`, `graphql_public`, `private`, `public`, `realtime`, `storage`, `supabase_migrations` e `vault`.
- Bucket do Storage: `central-maps`, privado (`public=false`), limite de 209.715.200 bytes (200 MiB), sem lista explícita de MIME types.
- Não foram encontradas sequences nos schemas `public`, `private` ou `storage` na consulta ao catálogo.
- Os privilégios padrão do schema `public` incluem permissões amplas de tabela para `anon`, `authenticated` e `service_role`, além de EXECUTE em funções. A aplicação depende das políticas RLS para restringir o acesso às linhas; portanto, uma baseline deve reproduzir e testar os grants e as policies em conjunto, nunca presumir que RLS substitui GRANT.
- A tabela `platform_admin_sessoes_dispositivo` não concede privilégios diretos de tabela a `anon`/ `authenticated` na verificação por `has_table_privilege`; `service_role` tem acesso. A tabela `platform_admins` não possui policies, então o RLS bloqueia acesso direto por roles sujeitas a RLS, mesmo quando há privilégios SQL.

Esses dados são observações do ambiente de testes, não recomendação para ampliar permissões em novas instalações. A baseline deve declarar explicitamente os grants mínimos e validar que tabelas sem policies continuem inacessíveis por chamadas diretas.

## Políticas RLS por tabela

O catálogo mostrou políticas em 24 das 29 tabelas. As cinco tabelas sem políticas estão listadas acima. As tabelas com políticas incluem:
- Administração SaaS: `empresas`, `planos`, `assinaturas`, `instancias`, `eventos_provisionamento`, `auditoria_plataforma`.
- Tenant e unidades: `empresa_membros`, `unidades`, `usuarios_unidades`.
- Operação: `ordens_servico`, `pecas_catalogo`, `estoque_movimentacoes`, `frotas`, `componentes_frota`, `instalacoes_frota`, `movimentacoes_componentes_frota`, `transferencias_componentes_frota`, `historico_edicoes`, `central_maps_files`.
- Dispositivos e transporte: `dispositivos_acesso`, `sessoes_dispositivo_ativas`, `ct_dispositivos`, `ct_motoristas`, `ct_viagens`.

As policies foram consultadas por nome e comando; a revisão de autorização por perfil ainda exige testes com usuários de cada papel em uma instância descartável. A leitura de ACLs explícitas confirmou grants amplos para `anon` e `authenticated` na maioria das tabelas públicas. A conferência direta de `pg_policies` retornou 59 policies públicas, todas destinadas exclusivamente a `{authenticated}`; nenhuma policy pública/anon foi encontrada. Assim, embora `anon` tenha grants SQL em muitas tabelas, o RLS atualmente bloqueia o acesso direto desse papel. A baseline deve preferir grants mínimos e preservar essa ausência de policies para `anon`, validando o comportamento antes de qualquer mudança.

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

A migration `20261208005324_restrict_internal_audit_trigger_functions` já está sincronizada entre o banco de testes e a branch. A verificação pós-aplicação confirmou que as duas funções de trigger continuam anexadas e que a execução direta foi revogada de `PUBLIC`, `anon`, `authenticated` e `service_role`; o owner `postgres` mantém a permissão necessária.

## Dependências conhecidas para uma baseline

As migrations SaaS atualmente presentes não formam, sozinhas, uma sequência inicial completa:
- A migration de membros/unidades depende de `public.empresas`, schema `private` e helper `private.saas_is_platform_admin_user` já existentes.
- A RPC de vínculo depende de `private.saas_is_platform_admin_user` e de `auditoria_plataforma`.
- O schema operacional depende de `empresas`, `unidades`, `empresa_membros` e usuários Auth.
- As policies tenant dependem dos helpers privados criados na fundação e de todas as tabelas operacionais.
- O isolamento de Storage depende do bucket e das tabelas/helpers anteriores.

Portanto, uma baseline não pode ser criada apenas concatenando os oito arquivos visíveis. Primeiro é necessário recuperar ou reproduzir com validação os objetos da fundação ausente: schema `private`, tabelas SaaS centrais, RPCs de administração/provisionamento, funções auxiliares, grants e policies iniciais.

## Recuperação em branch histórica: achado e ressalvas

Foi localizada na branch `feature/comercial-multiempresa` uma sequência SaaS antiga com cinco arquivos relacionados:

- `20261102084646_create_saas_control_plane_core.sql`
- `20261103015958_saas_assinaturas_admin_policies.sql`
- `20261104010536_saas_provisioning_review_statuses.sql`
- `20261201221033_saas_security_atomic_provisioning_audit.sql`
- `20261201221708_saas_admin_mutations_atomic.sql`

Essa sequência é útil como referência histórica de estrutura e de regras de negócio, mas **não pode ser reaproveitada como baseline**:
- O próprio primeiro arquivo se identifica como “Reconstructed baseline”, não como exportação original.
- As policies e funções antigas usam um UUID de administrador fixo que não corresponde a nenhum dos administradores atuais em `platform_admins`.
- A migration de segurança exige MFA AAL2, em desacordo com a decisão atual do produto de usar somente e-mail e senha.
- A sequência antiga contém versões de policies, funções e operações atômicas anteriores às correções atuais.
- O conjunto não cobre toda a fundação atual, incluindo o modelo de identidade de administrador e o schema privado no formato atual.

A comparação confirmou que as colunas atuais de `empresas`, `planos` e `assinaturas` coincidem com as estruturas básicas daquele arquivo antigo, mas isso não prova equivalência dos demais objetos nem das regras de autorização. Os arquivos antigos devem permanecer apenas como fonte de comparação; não copiá-los para a branch atual nem executá-los no projeto de testes.

## Snapshots de referência já salvos na branch

Os seguintes arquivos foram extraídos por consultas de catálogo no banco SaaS de testes e conferidos no GitHub:

- `docs/reference/saas-core-tables.snapshot.sql`: 13 tabelas centrais SaaS, colunas, defaults, constraints e ativação de RLS.
- `docs/reference/saas-functions.snapshot.sql`: 27 funções `public` e `private`, definições e grants EXECUTE observados.
- `docs/reference/saas-rls-policies.snapshot.sql`: 63 políticas RLS atuais nos schemas `public` e `storage`.
- `docs/reference/saas-triggers.snapshot.sql`: 17 triggers não internos de `public` e `storage`.
- `docs/reference/saas-indexes.snapshot.sql`: 102 índices observados em `public` e `storage`.
- `docs/reference/saas-privileges-storage.snapshot.sql`: extensões, bucket `central-maps`, ACLs explícitas de schemas e tabelas.

**Atenção:** os arquivos são snapshots de referência, não migrations prontas. Em particular, o snapshot de tabelas cobre apenas as tabelas centrais SaaS, não o espelho operacional completo. O snapshot adicional de privilégios/Storage registra as ACLs e o bucket observados, mas não substitui a configuração de autenticação, os dados iniciais nem a criação gerenciada dos schemas/extensões do Supabase. Não aplicar diretamente em banco existente.

## Próximas etapas seguras

1. Recuperar o SQL exato das 14 migrations a partir de qualquer histórico/backup disponível; se impossível, reconstruir objeto por objeto a partir dos catálogos do banco de testes.
2. Exportar um dump completo do schema atual do projeto de testes, incluindo funções, triggers, policies, grants, índices, constraints, extensões e configurações relevantes do Storage.
3. Separar explicitamente os objetos SaaS dos objetos operacionais que também existem nesse banco.
4. Gerar uma baseline em pasta/branch isolada e testar a reconstrução em projeto Supabase descartável e vazio.
5. Comparar estrutura e comportamento do banco reconstruído com o banco de testes atual, incluindo autenticação por e-mail/senha, cadastro de empresa/usuários, planos, assinaturas, auditoria e provisionamento.
6. Não executar a baseline no banco de testes atual e não tocar no Supabase operacional/produção sem autorização expressa.

## Limitações desta leitura

O inventário foi obtido por consultas de catálogo, inspeção das quatro funções públicas SECURITY DEFINER e pelos Advisors. Não substitui um dump SQL integral nem valida todos os caminhos de execução da aplicação. Nenhuma tabela, dado, política, função ou configuração foi alterada durante esta leitura.
