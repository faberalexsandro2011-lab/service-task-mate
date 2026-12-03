# Central OS SaaS — plano de unificação

## Objetivo
Transformar o Central OS atual em uma única aplicação SaaS multiempresa, com um único endereço e uma única autenticação. Os módulos de Ordens de Serviço e Central Frotas permanecem integrados na mesma aplicação. Cada usuário enxerga somente as empresas e unidades às quais possui vínculo.

## Estado confirmado nesta branch
- Aplicação existente em React 19 + TanStack Start + Supabase JS.
- Rotas operacionais existentes: dashboard, painel, técnico, histórico, análises, solicitações e Central Frotas.
- Login atual usa Supabase Auth e consulta `usuarios_unidades` para encaminhamento por perfil.
- O projeto Supabase desta branch foi configurado para o projeto de testes `nkkawojpnjdlwqmxlsto`.
- O banco de testes contém a fundação SaaS: `platform_admins`, `empresas`, `planos`, `assinaturas`, `instancias`, `eventos_provisionamento` e `auditoria_plataforma`, todas com RLS habilitado.
- O administrador principal já está registrado em `platform_admins`.
- Nenhum deploy ou migração operacional foi executado nesta etapa.

## Inventário estático encontrado nas migrations do repositório
O repositório contém migrations de mais de uma fase do Central OS. As tabelas operacionais identificadas são:
- Identidade/perfis: `profiles`, `user_roles`, `usuarios_unidades`, `sessoes_dispositivo_ativas`.
- Organização: `unidades`.
- Ordens de Serviço: `ordens_servico`, `historico_edicoes`, `solicitacoes_os`.
- Estoque de peças: `pecas_catalogo`, `estoque_movimentacoes`.
- Central Frotas: `frotas`, `componentes_frota`, `instalacoes_frota`, `movimentacoes_componentes_frota`, `transferencias_componentes_frota`, `central_frota_auditoria`.
- A fundação SaaS no banco de testes contém ainda: `platform_admins`, `empresas`, `planos`, `assinaturas`, `instancias`, `eventos_provisionamento`, `auditoria_plataforma`.

As migrations mostram que OS, estoque e Central Frotas já têm vínculos por unidade e políticas RLS voltadas ao cenário atual de uma organização com várias unidades. Isso é uma boa base para a evolução; não equivale ainda a isolamento entre empresas.

### Pontos que precisam ser resolvidos antes de habilitar multiempresa
1. Adicionar `empresa_id` e chaves estrangeiras compostas/validações de consistência em todas as entidades operacionais, garantindo que OS, estoque, frotas, componentes, instalações e transferências só apontem para unidades da mesma empresa.
2. Evoluir `usuarios_unidades` para permitir vínculo de um usuário com uma ou mais empresas/unidades, sem quebrar o login atual nem os perfis existentes.
3. Substituir verificações globais de perfil por verificações de vínculo dentro da empresa/unidade ativa.
4. A migration de auditoria do Central Frotas contém uma função administrativa vinculada diretamente a um UUID individual. Isso precisa virar uma permissão administrável e auditável, nunca uma regra fixa copiada para cada cliente.
5. A migration inicial impõe unicidade global ao número de série de componentes. No SaaS, a regra precisa ser definida e aplicada no escopo correto (empresa ou global, conforme a regra de negócio), evitando colisões entre clientes.
6. Os códigos de unidades atuais são restritos a uma lista fixa de três unidades. O SaaS deve permitir que cada empresa cadastre suas próprias unidades.
7. Revisar todas as funções `SECURITY DEFINER`, permissões EXECUTE, policies, triggers, views, realtime e qualquer função que hoje pressuponha gestor global ou uma única empresa.
8. O tipo gerado em `src/integrations/supabase/types.ts` está incompleto em relação ao esquema operacional encontrado nas migrations; deverá ser regenerado a partir do banco de teste consolidado.

## Arquitetura-alvo recomendada
Usar uma única aplicação, um único projeto Supabase de autenticação e um banco operacional multi-tenant compartilhado, com isolamento por `empresa_id` e, quando aplicável, `unidade_id`.

A tabela `instancias` existente representa provisionamento de projetos Supabase separados. Ela não deve ser usada para criar um projeto Supabase por cliente no modelo inicial de login único. Antes de ativar provisionamento, decidir se ela será mantida apenas para integrações/ambientes especiais ou substituída por metadados de provisionamento lógico dentro do banco compartilhado.

## Regras obrigatórias de isolamento
1. Toda entidade operacional pertencente a uma empresa deve ter `empresa_id` obrigatório.
2. Entidades vinculadas a uma unidade também devem ter `unidade_id` e validar que a unidade pertence à mesma empresa.
3. O vínculo do usuário com empresa/unidade e o perfil devem ser verificados no banco; nunca confiar em `empresa_id` enviado pelo navegador.
4. RLS deve negar por padrão e autorizar com base em vínculos ativos.
5. Administrador da plataforma é distinto de administrador/gestor de uma empresa.
6. Funções privilegiadas devem ser server-side, com validação explícita de papel, MFA quando exigido, auditoria e idempotência.
7. Não migrar nem copiar dados de produção até haver inventário, backup, mapeamento, ensaio de migração e plano de reversão.

## Sequência de implementação
1. Inventariar tabelas operacionais, chaves estrangeiras, políticas RLS, funções, triggers, storage e dependências do frontend.
2. Projetar migração aditiva para `empresas`, `unidades`, vínculos de usuários e colunas `empresa_id` nas entidades operacionais.
3. Criar políticas RLS e testes negativos para impedir leitura/escrita cruzada entre empresas.
4. Integrar o contexto de empresa/unidade no login e no roteamento sem quebrar os perfis atuais.
5. Integrar OS e Central Frotas no mesmo contexto multiempresa.
6. Implementar painel da plataforma para empresas, planos, assinaturas, auditoria e provisionamento.
7. Testar com duas empresas fictícias e usuários isolados; validar MFA e operações por perfil.
8. Somente após aprovação, planejar migração da produção e ativação do domínio oficial.

## Bloqueios antes de codificar a migração operacional
- O banco de testes atual contém somente a fundação SaaS; não contém o esquema operacional completo nem dados reais do Central OS.
- As migrations do repositório ajudam a reconstruir o esquema, mas não provam que representam exatamente o estado atual do banco oficial (podem existir alterações feitas diretamente no painel ou migrations antigas divergentes).
- Para fazer uma cópia fiel e segura, falta obter um dump **somente do esquema** do banco oficial (sem dados, usuários, senhas, tokens ou chaves) ou uma autorização específica para executar consultas estritamente somente leitura no banco oficial. Nenhuma escrita deve ser feita nele.
- A configuração do projeto no repositório não comprova quais variáveis de ambiente estão configuradas na Vercel. Não publicar nem alterar essas variáveis nesta fase.
- É necessário decidir e validar o modelo de hospedagem compartilhada antes de implementar provisionamento por empresa.

## Critério de conclusão
Nenhuma etapa será marcada como concluída sem evidência: migração aplicada no ambiente de teste, políticas verificadas, testes de isolamento aprovados, build bem-sucedido e validação funcional. Produção permanece intacta até autorização expressa.


## Verificação do banco SaaS de testes (03/12/2026)
- Projeto `nkkawojpnjdlwqmxlsto` está ativo e saudável, PostgreSQL 17.
- As quatro migrations da fundação SaaS estão registradas e aplicadas.
- As sete tabelas da fundação estão presentes; somente `platform_admins` contém um registro (administrador da plataforma). Não há empresas, planos, assinaturas ou clientes cadastrados.
- O advisor de segurança reporta quatro tabelas com RLS sem policies (`auditoria_plataforma`, `eventos_provisionamento`, `instancias`, `platform_admins`). Isso é intencional no desenho atual: acesso direto fica bloqueado e as operações devem ocorrer por funções server-side. Deve ser validado por testes de acesso negado antes de produção.
- O advisor também reporta proteção contra senhas vazadas desativada. A tentativa anterior de habilitar esse recurso foi bloqueada pelo nível do plano Supabase; não é impeditivo para continuar a arquitetura, mas deve permanecer registrado como risco de autenticação.
- Nenhuma migration operacional foi aplicada ao banco SaaS de testes e nenhuma consulta/escrita foi executada no banco oficial.


## Auditoria de identificação do banco operacional (03/12/2026)
A identificação do banco operacional foi confirmada por evidências de migrações e estrutura, em consultas estritamente somente leitura:
- Projeto Supabase operacional: `idqegjtqvrxytscwsqgc`, nome exibido no painel `central-os-multiunidade-teste`, estado ACTIVE_HEALTHY, região `sa-east-1`, PostgreSQL 17.11.
- O histórico contém a sequência de migrações operacionais entre 21/10 e 27/11/2026, cobrindo multiunidades, OS, permissões, solicitações, sessões de dispositivo e Central Frotas (estoque, instalações, QR público, transferências e auditoria).
- Contagens atuais verificadas: 399 ordens de serviço, 4 unidades, 288 frotas e 29 componentes. Isso confirma que o projeto contém dados operacionais atuais; o nome com sufixo "teste" é apenas um rótulo e não deve ser usado sozinho para classificar o ambiente.
- O projeto `nkkawojpnjdlwqmxlsto` permanece sendo o ambiente de desenvolvimento/testes do SaaS; não contém dados operacionais de clientes.

## Fundação multiempresa aplicada no SaaS de testes (03/12/2026)
Migration `saas_company_membership_and_units` aplicada somente em `nkkawojpnjdlwqmxlsto`:
- `empresa_membros`: vínculo de usuários a empresas, permitindo participação em mais de uma empresa e papéis de proprietário/admin/gestor/membro.
- `unidades`: unidades pertencentes a uma empresa, com código único por empresa.
- `usuarios_unidades`: vínculo do usuário com uma ou mais unidades, perfil por unidade e FKs compostas que garantem consistência entre empresa, membro e unidade.
- Funções de autorização em schema privado verificam associação ativa e papel de administrador da empresa.
- RLS habilitado nas três tabelas. A leitura da empresa e das unidades depende de vínculo ativo; a gestão de unidades e vínculos de unidade depende de admin/proprietário da empresa. A criação/alteração de membros da empresa continua reservada a operações server-side.
- Verificação sob role `authenticated` usando o administrador de plataforma sem vínculo de cliente: zero linhas visíveis em `empresas`, `empresa_membros`, `unidades` e `usuarios_unidades`, confirmando negação por padrão para quem ainda não pertence a um tenant.
- Advisors de segurança não apontaram novas falhas decorrentes desta migration. Permanecem os quatro avisos INFO de tabelas internas sem policies (intencionalmente server-side) e o aviso WARN de proteção contra senhas vazadas desativada, já documentado.

## Próxima sequência técnica
1. Reconstituir no banco SaaS de testes o esquema operacional sem copiar dados reais, preservando as migrations de origem como referência e removendo dependências de UUIDs/perfis globais.
2. Migrar as tabelas operacionais para o modelo com `empresa_id` e chaves estrangeiras compostas para `unidades`; cobrir OS, estoque, frotas, componentes, instalações, movimentações, transferências, mapas e Central Transporte.
3. Reescrever as policies e funções `SECURITY DEFINER` para resolver autorização por empresa/unidade ativa, removendo regras fixas de usuário e códigos de unidade.
4. Integrar o seletor de empresa/unidade e o contexto de sessão ao login existente; só então ligar as rotas operacionais ao tenant.
5. Criar painel de administração SaaS para cadastro de empresas, planos, assinaturas e convites, com MFA e auditoria.
6. Testar isolamento cruzado com duas empresas fictícias e usuários separados; executar build/testes automatizados antes de qualquer PR de integração.
7. Manter produção e Vercel sem alterações até validação e autorização de publicação.

**Limite mantido:** nenhuma escrita, migration, deploy ou alteração de configuração foi executada no projeto operacional `idqegjtqvrxytscwsqgc`. Todas as alterações de schema desta etapa foram limitadas ao banco SaaS de testes.

- Migration version `20261203220156` foi registrada no histórico do banco e o SQL correspondente foi commitado em `supabase/migrations/20261203220156_saas_company_membership_and_units.sql`.
- Tipos TypeScript foram gerados a partir do banco SaaS de testes e salvos separadamente em `src/integrations/supabase/saas-types.ts`. Eles não substituem `types.ts` operacional, que ainda representa o Central OS atual; a união dos tipos só deve ocorrer depois que o esquema operacional for reconstruído e validado no banco SaaS.

- RPC `saas_admin_vincular_membro_empresa` aplicada na migration `20261203220422_saas_admin_company_membership_rpc`. Ela permite ao backend vincular um usuário existente como proprietário/admin/gestor/membro, reativa o vínculo e registra auditoria. EXECUTE está restrito a `service_role`; `anon` e `authenticated` não podem chamá-la diretamente. O SQL correspondente está versionado com o mesmo timestamp no repositório.
- A RPC valida que o ator informado está cadastrado como administrador da plataforma. A futura ação server-side ainda deverá validar a sessão do administrador em MFA AAL2 antes de chamar a RPC; a chave `service_role` nunca poderá ir ao navegador.
- Tipos SaaS foram regenerados após a RPC, mantendo o arquivo separado dos tipos operacionais.

## Inventário confirmado diretamente no banco operacional
A listagem de tabelas e colunas do projeto `idqegjtqvrxytscwsqgc` confirmou 20 tabelas públicas, todas com RLS habilitado:

| Módulo | Tabelas | Registros observados |
|---|---|---:|
| Organização e acesso | `unidades`, `usuarios_unidades`, `dispositivos_acesso`, `sessoes_dispositivo_ativas` | 4 unidades; 15 vínculos; 128 dispositivos; 8 sessões |
| Ordens de Serviço | `ordens_servico`, `historico_edicoes` | 399 OS; 170 eventos de histórico |
| Estoque de peças | `pecas_catalogo`, `estoque_movimentacoes` | 10 itens; 21 movimentações |
| Central Frotas | `frotas`, `componentes_frota`, `instalacoes_frota`, `movimentacoes_componentes_frota`, `transferencias_componentes_frota`, `central_frota_auditoria` | 288 frotas; 29 componentes; 38 instalações; 33 movimentações; 1 transferência; 12 registros de auditoria |
| Mapas | `central_maps_files` | 1 arquivo cadastrado |
| Central Transporte | `ct_dispositivos`, `ct_motoristas`, `ct_viagens`, `ct_viagem_equipamentos`, `ct_viagem_eventos` | tabelas presentes, sem registros no momento da consulta |

A contagem de registros é um retrato do momento da consulta, não um valor fixo. Nenhum conteúdo de OS, cadastro pessoal, dispositivo ou viagem foi extraído; foram consultados apenas metadados e contagens.

## Observação importante sobre autenticação e rotas existentes
A inspeção do fluxo atual mostra que `src/routes/index.tsx` e `src/routes/_authenticated/route.tsx` ainda resolvem o perfil com as RPCs e consultas legadas do Central OS (incluindo a lógica histórica de `usuarios_unidades` e `has_role`). A estrutura SaaS nova tem associação empresa/membro e vínculo por unidade, mas ainda não está ligada ao login. Não alterar esse fluxo antes de reconstruir o esquema operacional no banco de testes e criar um resolvedor de contexto de empresa/unidade compatível com os dois modelos durante a transição. Isso evita redirecionamentos incorretos ou perda de acesso no sistema atual.

## Regras de autorização legadas que precisam ser substituídas
A leitura das definições reais das funções no banco operacional confirmou dependências que não podem ser copiadas literalmente para um SaaS multiempresa:
- `private.is_active_gestor_central()` concede escopo global quando o usuário possui perfil `gestor_central` com `unidade_id IS NULL`. No SaaS, o escopo deve ser restrito à empresa do vínculo.
- `public.central_frota_e_admin()` compara `auth.uid()` com um UUID individual fixo. Essa exceção precisa ser removida e substituída por papel/permissão administrável por empresa, com auditoria.
- `public.central_frota_pode_gerenciar_estoque(p_unidade_id)` contém regras de perfil codificadas diretamente; precisa distinguir leitura/cadastro operacional de movimentação de estoque conforme a matriz de permissões aprovada.
- `public.central_frota_tem_acesso(p_unidade_id, p_gerenciar)` atualmente não usa o parâmetro `p_gerenciar` na decisão. A versão SaaS deve separar explicitamente acesso de leitura e permissão de gestão.
- `public.has_role` e `public.usuario_e_gestor_operacional` dependem do modelo atual de `usuarios_unidades`; devem receber escopo empresa/unidade e nunca confiar em um user_id fornecido pelo cliente.
- A trigger `central_frota_gravar_auditoria_admin` grava mudanças, mas a autorização administrativa está separada em função global. A reimplementação deverá preservar o histórico e adicionar o identificador da empresa à auditoria.

Essas constatações foram obtidas lendo definições de funções; nenhuma função, policy ou trigger foi alterada no banco operacional.
