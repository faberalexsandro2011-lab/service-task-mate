# Arquitetura multiempresa — controle central e instância por cliente

**Status:** documento de referência atualizado conforme a decisão vigente.  
**Branch:** `feature/comercial-multiempresa`.  
**Não autoriza:** provisionar projetos, aplicar migrations, importar dados reais, alterar produção ou contratar recursos.

> Este documento substitui a proposta anterior de banco operacional compartilhado e de arquitetura garantidamente gratuita. Custo zero não é premissa nem garantia do modelo vigente.

## 1. Projetos e responsabilidades

### Plano de controle SaaS

Reutilizar o projeto Supabase existente:
- Nome operacional conhecido: `CM_TRANSPORTE`.
- Referência: `kjdkciptyrgarhfvmzxq`.
- Região: `sa-east-1`.
- Organização: `OS_SOLINF`.

Esse projeto será exclusivamente o plano de controle SaaS: empresas, planos, assinaturas, referências de instâncias, eventos de provisionamento e auditoria da plataforma.

As tabelas antigas `ct_*` e seus dados devem permanecer preservados, sem renomeação, exclusão, migração ou mistura com as entidades SaaS. O ambiente `central-transporte-admin-test` está vinculado a esse projeto e também deve ser preservado.

### Instâncias operacionais

Cada empresa cliente terá um projeto Supabase operacional próprio. Nele ficarão:
- usuários e autenticação da empresa;
- unidades, OS, técnicos e permissões;
- estoque, peças, movimentações e histórico;
- dispositivos e dados operacionais.

Não haverá banco operacional compartilhado entre empresas. A separação por projeto reduz a superfície de vazamento entre tenants, mas não elimina a necessidade de RLS, autorização server-side e testes de segurança dentro de cada instância.

## 2. Fluxo de resolução de empresa

1. O usuário autentica-se na instância atribuída à sua empresa.
2. O backend valida a associação usuário/empresa e o estado comercial no plano de controle, conforme contrato de integração.
3. O backend resolve a instância autorizada e entrega somente os dados públicos necessários à conexão.
4. O navegador não pode escolher livremente `project_ref`, URL ou empresa para trocar de tenant.
5. Ações administrativas e de provisionamento são verificadas no servidor e registradas na auditoria.

Não compartilhar chaves privilegiadas entre instâncias. Não criar FK entre bancos diferentes; sincronizações devem usar APIs autenticadas, idempotentes e com payload mínimo.

## 3. Modelo operacional por empresa

Cada projeto operacional mantém seu próprio conjunto de usuários, unidades, OS, estoque e demais dados. O modelo atual do Central OS ainda exige revisão para assegurar autorização por unidade e papel, incluindo:
- policies RLS;
- funções SECURITY DEFINER e RPCs;
- views e relatórios;
- Realtime e Storage;
- dispositivos, notificações, exportações;
- cache/offline e sincronização.

Os riscos identificados no código atual devem ser corrigidos e testados antes de cadastrar clientes reais.

## 4. Custos e limites

Não prometer custo zero. Antes de provisionar cada empresa, consultar preços, limites, região, capacidade e regras vigentes do provedor. Apresentar o custo estimado e obter aprovação humana explícita, inclusive para recursos recorrentes. Projetos gratuitos podem ter limites, pausas e restrições de disponibilidade incompatíveis com compromissos comerciais.

## 5. Testes obrigatórios

- Duas empresas sintéticas com projetos operacionais distintos.
- Usuário de A não autentica nem acessa o projeto de B.
- Backend não resolve uma instância sem associação válida e status permitido.
- Empresa suspensa não inicia novas sessões/operações segundo a política definida.
- Chaves secretas não aparecem no bundle, browser, logs ou respostas.
- Provisionamento repetido não cria projetos, instâncias ou usuários duplicados.
- Backup e restauração são testados.
- RPCs, Realtime, Storage, relatórios e sincronização são verificados.

## 6. Sequência segura

1. Completar inventário do controle e recuperar a migration baseline ausente do repositório.
2. Resolver drift entre histórico de migrations do banco e arquivos versionados.
3. Revisar RLS, grants, policies, auditoria e identidade administrativa do CM_TRANSPORTE.
4. Finalizar contrato server-side de provisionamento e resolução de instância.
5. Preparar migrations operacionais versionadas e pipeline de provisionamento.
6. Criar tenants sintéticos somente após autorização específica para criação de recursos.
7. Executar testes de segurança, backup, restauração e regressão.
8. Apresentar evidências e custos antes de qualquer piloto.

## 7. Proteção de ambientes

- Não alterar o Supabase oficial do Central OS (`idqegjtqvrxytscwsqgc`).
- Não alterar o Ovos Harmonia (`teaxurxpkdvqymvwimsm`).
- Não excluir o CM_TRANSPORTE nem suas tabelas `ct_*`.
- Não publicar em produção nem executar migrations sem autorização específica.
