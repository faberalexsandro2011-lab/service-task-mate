# Comparação do schema operacional — SaaS de testes

Data: 2026-12-08  
Origem do estado atual: Supabase de testes `nkkawojpnjdlwqmxlsto`  
Branch comparada: `feat/central-os-saas-unificacao`

> Relatório de leitura. Nenhum SQL foi executado para alterar o banco. Não é uma migration.

## Resultado

A migration `20261203221010_central_os_operational_tenant_schema.sql` declara **18 tabelas operacionais**. A comparação dos nomes e da ordem de todas as colunas declaradas contra o catálogo atual do Supabase de testes encontrou **correspondência exata nas 18 tabelas**: nenhuma coluna ausente e nenhuma coluna extra.

| Tabela | Colunas |
|---|---:|
| ordens_servico | 33 |
| pecas_catalogo | 10 |
| estoque_movimentacoes | 13 |
| dispositivos_acesso | 13 |
| historico_edicoes | 8 |
| sessoes_dispositivo_ativas | 4 |
| central_maps_files | 15 |
| frotas | 14 |
| componentes_frota | 13 |
| instalacoes_frota | 17 |
| movimentacoes_componentes_frota | 12 |
| transferencias_componentes_frota | 17 |
| ct_motoristas | 9 |
| ct_dispositivos | 11 |
| ct_viagens | 18 |
| ct_viagem_equipamentos | 10 |
| ct_viagem_eventos | 8 |
| central_frota_auditoria | 10 |

## Migrations complementares já presentes na branch

A criação das tabelas é complementada por estes arquivos existentes:

- `20261203221050_tenant_scoped_delete_actions_and_unit_roles.sql`: corrige FKs com `ON DELETE SET NULL` por coluna e papéis por unidade.
- `20261203221320_tenant_aware_operational_rls_policies.sql`: cria helpers e policies tenant-aware para operações.
- `20261203221501_transfer_authorization_by_company_or_origin_manager.sql`: ajusta autorização de transferência.
- `20261203221745_unit_scoped_operational_read_policies.sql`: limita leituras operacionais às unidades permitidas.
- `20261203222042_central_maps_storage_tenant_isolation.sql`: configura bucket privado e policies de Storage.
- `20261203222106_central_maps_storage_path_tenant_prefix.sql`: exige prefixo de UUID da empresa no caminho dos arquivos.

## Conclusão e limites

- O schema operacional não precisa ser reconstruído do zero: a migration de criação e as migrations complementares estão versionadas na branch.
- A igualdade de colunas não prova igualdade de constraints, defaults, índices, triggers, policies ou grants. Esses objetos precisam ser comparados separadamente antes de uma baseline.
- As tabelas `ct_viagem_equipamentos`, `ct_viagem_eventos` e `central_frota_auditoria` não têm policies RLS no estado atual; isso deve ser preservado e validado com chamadas diretas e endpoints confiáveis.
- Não foram feitos testes funcionais com usuários reais nesta etapa.
- Não foi alterado o banco SaaS de testes, o banco operacional, a produção ou qualquer deployment.

## RLS e triggers observados no estado atual

As 18 tabelas operacionais estão com RLS habilitado. A consulta ao catálogo encontrou 36 policies distribuídas em 15 tabelas; três tabelas permanecem sem policies:

- `central_frota_auditoria`
- `ct_viagem_equipamentos`
- `ct_viagem_eventos`

As 36 policies existentes são destinadas a `authenticated`. A ausência de policies nas três tabelas acima significa que o acesso direto sujeito a RLS permanece bloqueado; não criar policies permissivas sem mapear os endpoints confiáveis.

A consulta de triggers não internos anexados diretamente às 18 tabelas operacionais retornou zero triggers. Isso não prova ausência de auditoria: ela pode ocorrer por RPCs, Edge Functions ou backend. Antes de considerar a auditoria de frota completa, mapear os caminhos de escrita de frotas/componentes e confirmar onde `central_frota_auditoria` recebe registros.
