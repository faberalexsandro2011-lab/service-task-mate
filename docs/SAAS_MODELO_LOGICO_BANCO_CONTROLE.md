# Modelo lógico do banco de controle SaaS — Central OS

**Branch de trabalho:** `feature/comercial-multiempresa`  
**Projeto de controle escolhido:** `CM_TRANSPORTE` — Supabase `kjdkciptyrgarhfvmzxq`.  
**Status:** documentação do schema existente; não cria nem altera tabelas.

## Objetivo

Definir o banco central de controle comercial do SaaS. O CM_TRANSPORTE não armazena ordens de serviço, técnicos, estoque ou histórico operacional dos clientes. Esses dados permanecem em projetos Supabase independentes, um por empresa.

## Separação de responsabilidades

### Banco de controle — CM_TRANSPORTE

Armazena:
- cadastro e estado comercial das empresas;
- planos, limites e recursos;
- assinaturas e períodos de vigência;
- referência e estado de provisionamento de cada instância;
- eventos e tentativas de provisionamento;
- trilha administrativa de ações da plataforma.

### Banco operacional — um projeto por empresa

Armazena:
- usuários e autenticação da empresa;
- unidades, OS, técnicos e permissões;
- estoque, peças, movimentações e histórico;
- dispositivos e demais dados operacionais.

Não criar tabelas operacionais compartilhadas entre clientes. As tabelas legadas `ct_*` do CM_TRANSPORTE permanecem preservadas e separadas do plano de controle; não fazem parte do schema operacional de nenhum tenant.

## Estrutura SaaS existente inventariada

As seis tabelas já existem no schema `public` do CM_TRANSPORTE:

### 1. `empresas`

`id`, `nome_legal`, `nome_exibicao`, `slug`, `documento_fiscal`, `email_administrativo`, `status`, `created_at`, `updated_at`.

O slug é único e normalizado. O status observado admite `ativa`, `suspensa`, `encerrada` e `provisionando`.

### 2. `planos`

`id`, `codigo`, `nome`, `descricao`, `limite_usuarios`, `limite_unidades`, `recursos`, `ativo`, `created_at`, `updated_at`.

O código é único; limites aceitam valores não negativos ou nulos.

### 3. `assinaturas`

`id`, `empresa_id`, `plano_id`, `status`, `inicio_em`, `periodo_atual_inicio`, `periodo_atual_fim`, `cancelada_em`, `referencia_pagamento`, `created_at`, `updated_at`.

Relaciona empresa e plano. Status observados: `trial`, `ativa`, `atrasada`, `suspensa`, `cancelada` e `encerrada`.

### 4. `instancias`

`id`, `empresa_id`, `provedor`, `project_ref`, `project_url`, `publishable_key_ref`, `secret_ref`, `ambiente`, `status`, `versao_schema`, `provisionada_em`, `ultimo_health_check_em`, `created_at`, `updated_at`.

A referência do projeto é única. `secret_ref` deve apontar para um cofre server-side; nunca armazenar segredo privilegiado em texto acessível ao cliente.

### 5. `eventos_provisionamento`

`id`, `empresa_id`, `instancia_id`, `tipo`, `status`, `idempotency_key`, `tentativa`, `mensagem_segura`, `iniciado_em`, `finalizado_em`.

A chave de idempotência é única; tentativas devem ser positivas e eventos não devem conter segredos.

### 6. `auditoria_plataforma`

`id`, `ator_id`, `acao`, `entidade_tipo`, `entidade_id`, `resultado`, `metadados_minimos`, `ocorrido_em`.

A auditoria deve tornar-se append-only por desenho de privilégios e validação server-side. Na auditoria atual, `service_role` ainda possui privilégios de UPDATE/DELETE; portanto, a imutabilidade ainda não está garantida.

## Situação observada na auditoria

- As seis tabelas SaaS estavam vazias na consulta realizada.
- As tabelas legadas `ct_*` continham dados e devem ser preservadas.
- RLS estava habilitado nas seis tabelas SaaS.
- Policies administrativas de `empresas`, `planos` e `assinaturas` dependiam de UUID fixo de usuário.
- `instancias`, `eventos_provisionamento` e `auditoria_plataforma` não tinham policies para `authenticated`.
- Não foram encontrados triggers nem funções próprias em `public` na consulta realizada.
- O banco registra a migration `create_saas_control_plane_core`, mas o arquivo baseline correspondente não foi localizado na branch auditada.
- Há divergência a investigar entre o histórico de migrations do banco e os arquivos versionados.

Esses pontos são achados de auditoria, não autorização para corrigir diretamente o banco.

## Segurança e acesso

1. O banco de controle é exclusivo da plataforma; usuários de empresas não recebem acesso direto.
2. Operações administrativas devem passar por backend autenticado e autorizado.
3. MFA é obrigatório para administradores da plataforma; conferir AAL2 no servidor para ações protegidas.
4. O cliente operacional não recebe service-role key, token de provedor ou segredo do plano de controle.
5. O backend resolve a instância autorizada e retorna somente URL pública e chave publicável.
6. Suspensão bloqueia novas sessões e operações conforme política server-side; não apaga dados automaticamente.
7. Provisionamento, suspensão, encerramento e recuperação geram auditoria mínima.
8. Dados de OS e estoque permanecem exclusivamente na instância operacional da empresa.

## Decisões e pendências

- Confirmar trial, planos, preços, limites e cobrança.
- Definir política de instância de homologação e produção por empresa.
- Definir cofre de segredos, rotação e processo de provisionamento.
- Recuperar a migration baseline ausente e reconciliar o histórico de migrations.
- Substituir a dependência de UUID administrativo fixo por papéis de plataforma geridos com segurança.
- Fechar policies/grants das tabelas sem acesso autenticado direto, mantendo o acesso necessário exclusivamente no backend.
- Garantir auditoria append-only.
- Testar MFA, recuperação, revogação e fluxo administrativo completo.

## Limites desta etapa

Nenhum projeto foi criado ou excluído. Nenhuma tabela, policy, grant, migration, credencial, usuário ou dado foi alterado. Não houve deploy. O Central OS oficial e o Ovos Harmonia permanecem fora do escopo.
