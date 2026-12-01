# Página de ativação do administrador SaaS

## Implementação observada nesta branch

- Rota: `/admin-auth` (`src/routes/admin-auth.tsx`).
- Projeto de autenticação esperado nesta branch: CM_TRANSPORTE, Supabase `kjdkciptyrgarhfvmzxq`.
- A página cria um cliente Supabase independente e não importa o cliente operacional do Central OS.
- A identidade administrativa permitida nesta etapa está restrita a `faber.alexsandro2011@gmail.com`.
- O fluxo trata retorno por fragmento de sessão, token hash/OTP e PKCE.
- Confere a identidade autenticada antes de continuar.
- Permite definir senha no fluxo de convite e retomar a ativação com a senha já cadastrada.
- Não existe cadastro público nesta página.
- Nenhuma chave `service_role` é utilizada no navegador.

## Variáveis de ambiente

A página utiliza exclusivamente:
- `VITE_SAAS_CONTROL_SUPABASE_URL`
- `VITE_SAAS_CONTROL_SUPABASE_PUBLISHABLE_KEY`

Essas variáveis devem apontar para o CM_TRANSPORTE no ambiente de preview autorizado. Não reutilizar as variáveis operacionais `VITE_SUPABASE_URL` e `VITE_SUPABASE_PUBLISHABLE_KEY`.

A chave publishable pode estar no navegador. Nunca colocar service-role, secret key, senha de banco ou token administrativo em variável `VITE_*`.

## Callback — pendência identificada

O código atual contém uma URL fixa de preview em `ADMIN_AUTH_CALLBACK`. Isso não é adequado para múltiplos previews e ambientes. Antes de usar o fluxo em outro ambiente, o callback deve ser derivado de uma origem explicitamente permitida/configurada por ambiente, com validação contra allowlist. Não aceitar URL arbitrária fornecida pelo usuário.

A configuração do Supabase Auth deve permitir somente a URL HTTPS exata do callback do ambiente de teste. Não usar wildcard amplo, localhost ou domínio de produção nesta etapa. A URL fixa ainda não foi corrigida.

## MFA — implementação parcial existente

O código já implementa:
- consulta de fatores TOTP;
- cadastro de novo fator e apresentação de QR Code/segredo para configuração;
- desafio e verificação de código;
- conferência de que a sessão alcançou AAL2;
- desafio de fator já verificado ao retomar a ativação.

O login administrativo em `/admin-login` também exige fator TOTP verificado e AAL2 antes de encaminhar ao painel.

Isso comprova a existência de código para o fluxo principal, mas não comprova o funcionamento ponta a ponta em ambiente real. Não afirmar que MFA está totalmente homologado.

## Recuperação e testes pendentes

- Testar convite e ativação de ponta a ponta, incluindo links expirados e repetidos.
- Testar recuperação de senha; embora o callback reconheça `recovery`, ainda é necessário validar o fluxo completo.
- Definir e testar recuperação de fator TOTP perdido, sem deixar a conta permanentemente sem MFA.
- Testar revogação de sessões e fatores, reautenticação e auditoria.
- Validar callback por ambiente e allowlist de URLs.
- Verificar autorização no servidor e políticas do banco antes de liberar o painel.
- Confirmar que segredos não aparecem no bundle, logs ou respostas.

## Status

A implementação de senha e MFA TOTP está parcialmente presente na branch, com homologação ponta a ponta pendente. Nenhum convite foi enviado nesta revisão. Nenhuma configuração do Supabase Auth, variável de ambiente, policy, credencial ou deployment foi alterada.
