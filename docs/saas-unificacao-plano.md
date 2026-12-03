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
- O banco de testes atual possui somente as tabelas da fundação SaaS; não contém o esquema operacional completo.
- A configuração do projeto no repositório não comprova quais variáveis de ambiente estão configuradas na Vercel/Lovable. Não publicar nem alterar essas variáveis nesta fase.
- É necessário confirmar o inventário do esquema operacional de produção em modo somente leitura, sem executar alterações nele.
- É necessário definir o modelo de hospedagem compartilhada antes de implementar provisionamento por empresa.

## Critério de conclusão
Nenhuma etapa será marcada como concluída sem evidência: migração aplicada no ambiente de teste, políticas verificadas, testes de isolamento aprovados, build bem-sucedido e validação funcional. Produção permanece intacta até autorização expressa.
