# Central OS Comercial — arquitetura multiempresa

**Branch de trabalho:** `feature/comercial-multiempresa`  
**Status:** arquitetura de referência para planejamento; não autoriza provisionamento, migrations ou publicação.

## Objetivo

Preparar o Central OS para comercialização como SaaS, preservando a separação entre a plataforma de controle, os bancos operacionais dos clientes, o Central OS oficial e os sistemas legados.

## Decisão de arquitetura vigente

- O projeto Supabase `CM_TRANSPORTE`, referência `kjdkciptyrgarhfvmzxq`, será reutilizado exclusivamente como **plano de controle SaaS**.
- Cada empresa cliente terá sua própria instância Supabase operacional, separada das demais.
- O banco de controle não armazenará OS, técnicos, estoque, unidades ou histórico operacional dos clientes.
- As tabelas legadas `ct_*` e seus dados permanecem preservados no CM_TRANSPORTE, sem serem incorporados ao modelo SaaS nem usados como tabelas operacionais dos clientes.
- O Supabase oficial do Central OS (`idqegjtqvrxytscwsqgc`) e o Ovos Harmonia (`teaxurxpkdvqymvwimsm`) permanecem fora desta iniciativa e não devem ser alterados.
- O projeto `central-transporte-admin-test` tem vínculo com o CM_TRANSPORTE; por isso, excluir ou substituir o projeto quebraria esse ambiente de teste. O projeto será preservado.

## Responsabilidades

### Plano de controle — CM_TRANSPORTE

Armazena somente:
- empresas e seus estados comerciais;
- planos, limites e recursos contratados;
- assinaturas e vigências;
- referências não secretas das instâncias de cada empresa;
- eventos de provisionamento;
- auditoria das ações da plataforma.

As tabelas SaaS já existentes são: `empresas`, `planos`, `assinaturas`, `instancias`, `eventos_provisionamento` e `auditoria_plataforma`. Elas foram inventariadas e estavam vazias na auditoria registrada. Não inserir dados nem alterar schema sem autorização própria.

### Instância operacional de cada empresa

Armazena exclusivamente os dados daquela empresa:
- usuários e autenticação do tenant;
- unidades, ordens de serviço e técnicos;
- estoque, peças, movimentações e histórico;
- dispositivos e demais dados operacionais do Central OS.

Não compartilhar tabelas operacionais entre clientes. A resolução da instância deve ser feita por backend confiável, nunca por seleção livre de URL ou projeto pelo navegador.

## Provisionamento

O provisionamento futuro deve ser server-side, autenticado, idempotente e auditável. Antes de criar qualquer projeto:
1. validar empresa, assinatura, plano, limites e organização de destino;
2. apresentar região, recursos, custo vigente e impacto financeiro;
3. obter autorização humana explícita e específica para a criação;
4. criar e configurar a instância com migrations versionadas;
5. configurar Auth, RLS, papéis e primeiro gestor;
6. executar testes positivos e negativos de isolamento;
7. registrar resultado e versão do schema no plano de controle.

A aprovação de uma solicitação comercial não equivale à autorização para criar recursos externos. Nenhum provisionamento automático está autorizado nesta etapa.

## Segurança obrigatória

- Isolamento físico por projeto Supabase para cada empresa.
- Chaves privilegiadas e tokens administrativos somente no servidor/cofre de segredos.
- Nunca expor `service_role`, secret key, senha de banco ou token em variáveis `VITE_*`, bundle ou logs.
- O navegador recebe somente a URL e a chave publicável da instância validada pelo backend.
- MFA obrigatório para administradores da plataforma e autorização verificada no servidor.
- Auditoria de operações críticas, sem segredos ou dados operacionais desnecessários.
- Backups, restauração testada, exportação, retenção e encerramento documentados.
- Revisão LGPD e contratos antes de clientes reais.

## Limites e ambientes protegidos

Esta branch é de trabalho. Não alterar o Central OS oficial, o banco oficial, o Ovos Harmonia ou produção. Não executar migrations, DDL/DML, mudanças de RLS, alterações de variáveis, convites, criação de projetos ou deploy sem autorização específica.

## Pendências de aceite

- Recuperar e versionar a migration baseline do plano de controle, cujo registro existe no banco, mas cujo arquivo de origem não foi localizado na branch auditada.
- Resolver divergências entre migrations versionadas e migrations registradas no banco.
- Revisar policies/grants: algumas policies usam UUID administrativo fixo; tabelas de instâncias, eventos e auditoria não têm policies para authenticated; auditoria ainda não está garantidamente append-only.
- Completar revisão de RPCs, funções privilegiadas, Realtime, cache/offline e isolamento por empresa.
- Corrigir callback administrativo fixo para configuração segura por ambiente.
- Testar MFA, recuperação, revogação, auditoria e fluxo de acesso ponta a ponta.
- Definir custos, planos, cobrança, região, backup e operação antes de piloto comercial.
