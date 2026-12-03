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

## Espelhamento operacional multiempresa aplicado no banco SaaS (03/12/2026)
O esquema operacional foi recriado vazio no projeto de testes `nkkawojpnjdlwqmxlsto`, sem copiar registros da produção:
- 18 tabelas recriadas: OS, catálogo e movimentações de estoque, dispositivos e sessões, histórico de OS, mapas, frotas, componentes, instalações, movimentações, transferências, auditoria Central Frotas e as cinco tabelas do Central Transporte.
- Cada tabela operacional recebeu `empresa_id`; relações com unidades, OS, frotas, componentes, viagens e membros usam chaves estrangeiras compostas para impedir ligações entre empresas diferentes.
- Unicidade do número de série de componentes foi definida por empresa, permitindo que empresas diferentes tenham seus próprios equipamentos.
- Sessão de dispositivo é única por usuário dentro de cada empresa; os dispositivos são vinculados a um membro da empresa.
- RLS habilitado em todas as tabelas operacionais. As tabelas sem policies continuam bloqueadas para acesso direto, destinadas a gravação/leitura por endpoints confiáveis.
- Os perfis por unidade agora incluem `admin_unidade`, `gestor`, `gestor_os`, `tecnico` e `visualizador`. O papel global `gestor_central` não é mais um perfil de unidade: o alcance geral fica no vínculo de empresa, evitando unidade nula e privilégios globais acidentais.
- Ações de exclusão que anulam referências compostas foram ajustadas para limpar somente a coluna opcional, sem anular `empresa_id`.

Migrations aplicadas e versionadas:
- `20261203221010_central_os_operational_tenant_schema`
- `20261203221050_tenant_scoped_delete_actions_and_unit_roles`
- `20261203221320_tenant_aware_operational_rls_policies`
- `20261203221501_transfer_authorization_by_company_or_origin_manager`

## Regras RLS iniciais implementadas
- OS: membros com papel de empresa proprietário/admin/gestor podem ler entre unidades; vínculos de unidade permitem leitura local; técnicos atualizam somente OS atribuídas; criação e edição de gestão ficam limitadas ao escopo apropriado.
- Estoque: leitura para membros da empresa; cadastro e movimentação restritos a administrador da empresa ou gestor/admin da unidade.
- Central Frotas: membros podem consultar; técnicos podem cadastrar/editar frotas, componentes e instalações na unidade; estoque e transferências exigem gestores/administração. A transferência é iniciada por gestor da unidade de origem ou gestor/admin da empresa, e a gestão da transferência fica limitada às unidades envolvidas.
- Dispositivos: o próprio usuário consulta seu dispositivo; administração da empresa gerencia bloqueios.
- Central Transporte: cadastro de motoristas é visível a membros; gestão de dispositivos fica com gestores; viagens podem ser consultadas pela empresa. Ingestão de viagens, eventos e equipamentos permanece server-side.
- Auditorias da plataforma, auditoria de Central Frotas e tabelas internas de provisionamento continuam sem policies para usuários finais.

## Testes técnicos desta etapa
Testes executados em transações com rollback, sem deixar registros de exemplo:
- Um usuário associado somente à Empresa A visualizou 1 OS e 1 unidade da Empresa A, sem enxergar registros da Empresa B.
- A tentativa de associar uma OS da Empresa A a uma unidade da Empresa B foi bloqueada pela FK composta.
- Para um usuário com perfil técnico, os helpers retornaram: pode cadastrar/editar frota = `true`; pode gerir estoque = `false`; pode transferir componentes = `false`.
- As tabelas operacionais permaneceram com zero registros após os testes.
- RLS está habilitado em todas as tabelas operacionais. O advisor de segurança atualmente mostra 7 tabelas sem policies, todas intencionalmente server-side (auditorias, eventos/equipamentos de viagem, instâncias, provisionamento e administradores da plataforma), além do aviso já conhecido de proteção de senha vazada desativada no plano atual.

## Integração do código: bloqueio de segurança mantido
A inspeção dos arquivos de autenticação confirmou que o login e o layout autenticado ainda chamam RPCs legadas de dispositivo e consultam o modelo antigo de perfis. **Essas rotas ainda não foram alteradas**: a base operacional real não possui as tabelas novas do SaaS e apontar o login para o esquema novo antes de uma implantação coordenada causaria falha de acesso.
A branch continua sem deploy e sem alterações nas variáveis de ambiente da Vercel. O próximo passo no código é criar um resolvedor de contexto de empresa/unidade e endpoints server-side, testá-los contra o banco SaaS, e só então integrar o login com compatibilidade de transição.

- A leitura de OS, estoque, frotas, componentes, instalações, movimentações, motoristas e viagens foi refinada para respeitar também o vínculo com a unidade. Um membro comum não recebe automaticamente acesso a todas as unidades da empresa; proprietário/admin/gestor da empresa têm leitura transversal, enquanto demais usuários dependem do vínculo de unidade.
- O perfil técnico pode cadastrar/editar frotas, componentes e instalações da própria unidade, mas não pode gerir estoque nem transferir componentes.
- O perfil gestor da empresa pode consultar todas as unidades e iniciar transferências entre elas; o vínculo de unidade continua determinando onde pode criar/editar OS e administrar registros locais.

## Testes adicionais de matriz de permissões
- Técnico: leitura de unidade própria, cadastro de frota permitido, gestão de estoque negada e transferência negada.
- Gestor com vínculo na Unidade A1: leitura de A1 e A2 permitida; edição de OS na A1 permitida e na A2 negada; transferência entre unidades permitida.
- Usuário sem vínculo com Empresa B: não vê unidades nem OS da Empresa B.
- Todos os cenários foram executados em transações revertidas; nenhum dado fictício permaneceu.

## Primeira camada de contexto no código
Foi criado `src/lib/saas-context.ts`, com o resolvedor `resolveSaasTenantContext`. Ele recebe um cliente Supabase já autenticado no projeto SaaS, carrega empresas e unidades autorizadas pelas policies RLS, identifica papel de empresa e perfil de unidade e sinaliza quando a pessoa precisa escolher empresa ou unidade.
O resolvedor não importa o cliente operacional legado nem confia em IDs enviados pelo navegador para conceder acesso. Ainda não foi ligado ao login: a autenticação atual continua no projeto operacional e a mudança só ocorrerá depois de definida e validada a transição de identidade entre os dois projetos.

## Auditoria da identidade para o login único (03/12/2026)
Foram consultadas somente contagens agregadas nos dois projetos:
- Banco operacional: 15 usuários Auth, 11 identidades Auth, 1 tipo de provedor de identidade e 0 fatores MFA registrados em `auth.mfa_factors`.
- SaaS de testes: 1 usuário Auth, 1 identidade e 0 fatores MFA.
- O UUID do administrador de plataforma atualmente cadastrado no SaaS de testes não existe no Auth operacional; portanto, ele é uma conta de desenvolvimento separada e não deve ser tratado como identidade de produção.

A documentação atual do Supabase confirma que a migração entre projetos pode preservar `auth.users`, `auth.identities`, UUIDs e hashes de senha, desde que as tabelas Auth sejam exportadas/restauradas por backup/CLI. A migração normal invalida tokens existentes porque cada projeto tem chaves de assinatura próprias; usuários precisarão autenticar novamente após o corte. Reutilizar uma chave compartilhada antiga é uma possibilidade limitada, mas não será adotada sem uma análise de segurança específica. Referências oficiais: [Migrar usuários Auth entre projetos](https://supabase.com/kb/troubleshooting/migrating-auth-users-between-projects) e [Backup e restauração com CLI](https://supabase.com/docs/guides/platform/migrating-within-supabase/backup-restore).

**Estratégia de identidade proposta para o ambiente de testes:** preparar uma cópia controlada das tabelas Auth necessárias, preservando UUIDs e hashes, sem trazer sessões/tokens ativos; remapear o administrador da plataforma de teste para o UUID real do administrador principal; validar login, recuperação de senha, confirmação de e-mail e MFA; só depois ligar o resolvedor de tenant ao login. Essa cópia ainda não foi executada, pois exige exportação/restauração do schema Auth, não disponível por meio das consultas SQL usadas até aqui. Nenhum dado individual de usuário foi consultado ou copiado.

## Storage Central Maps isolado por empresa
O bucket privado `central-maps` foi recriado no SaaS de testes com limite de 200 MB por arquivo, igual ao bucket operacional observado.
- Upload, atualização e exclusão exigem papel de proprietário/admin/gestor da empresa.
- A leitura exige que o caminho do arquivo esteja registrado em `central_maps_files` e que o usuário seja membro ativo da empresa proprietária.
- Caminhos de arquivos devem começar com o UUID da empresa (`empresa_id/`) e a tabela de metadados possui CHECK que rejeita caminhos sem esse prefixo.
- Nenhum arquivo ou objeto da produção foi copiado. O bucket de testes está vazio.

Migrations:
- `20261203222042_central_maps_storage_tenant_isolation`
- `20261203222106_central_maps_storage_path_tenant_prefix`

- Detalhamento da identidade: as 11 identidades registradas usam somente o provedor `email`; os 15 usuários Auth têm vínculo em `usuarios_unidades`, sem vínculos órfãos e sem usuários Auth fora da matriz de unidades. Isso reduz a complexidade da migração: não há provedores OAuth externos nem fatores TOTP de usuário a reconfigurar neste momento.

## Validação automática da branch
Foi criado `.github/workflows/saas-branch-validation.yml`, acionado em pushes da branch de unificação e em pull requests para `main`. O pipeline executa instalação congelada com Bun, ESLint e build de produção. O workflow está ativo no GitHub; a integração ainda não retornou uma execução para o commit criado via integração, portanto o resultado de build permanece pendente de uma execução real. Nenhum deploy está configurado nesse workflow.
