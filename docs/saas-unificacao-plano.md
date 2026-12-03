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
