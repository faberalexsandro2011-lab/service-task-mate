# SaaS Central OS — acesso seguro do administrador da plataforma

## 1. Objetivo

Definir o acesso administrativo ao painel SaaS, separado dos acessos Gestor Central, ADM de Unidade e Técnico das empresas clientes.

O plano de controle da plataforma está no projeto Supabase `CM_TRANSPORTE` (`kjdkciptyrgarhfvmzxq`). A autenticação administrativa usa cliente Supabase próprio, separado do cliente operacional do Central OS.

## 2. Estado atual observado no código

Na branch `feature/comercial-multiempresa`:
- existe identidade administrativa restrita ao endereço autorizado no código;
- existe login por senha;
- existe cadastro e verificação de fator TOTP na rota de ativação;
- existe desafio MFA no login e verificação de AAL2 antes do acesso ao painel;
- existe retomada de ativação com senha já cadastrada;
- o callback de ativação ainda contém URL fixa de preview.

Esses itens são implementação de código, não evidência de homologação. Convite, login, MFA, recuperação e revogação ainda precisam de testes reais controlados.

## 3. Requisitos obrigatórios

- MFA TOTP obrigatório para administradores da plataforma.
- Verificação AAL2 no servidor para toda operação administrativa sensível; não confiar apenas em guarda de rota ou estado do navegador.
- Cadastro administrativo fechado, sem signup público.
- Identidade e papel de plataforma separados de qualquer papel de empresa cliente.
- Sessões com expiração, revogação e reautenticação para ações críticas.
- Auditoria de logins relevantes, recuperação e ações administrativas.
- Nenhuma senha, código MFA, token ou segredo em logs ou metadados de auditoria.
- Segredos de infraestrutura guardados somente no servidor/cofre.

## 4. Fluxo principal esperado

1. Administrador recebe convite controlado.
2. Callback validado por allowlist e ambiente.
3. Identidade é conferida no servidor.
4. Administrador define ou confirma a senha.
5. Administrador cadastra fator TOTP, se ainda não houver fator verificado.
6. Um desafio é concluído e a sessão alcança AAL2.
7. Login futuro exige senha e fator TOTP; o painel só é liberado após AAL2.
8. Cada ação privilegiada valida autorização no servidor e registra auditoria.

## 5. Recuperação e contingência

A recuperação da senha e a recuperação do segundo fator são processos distintos.

- Definir procedimento de recuperação de senha com link temporário, callback permitido e auditoria.
- Definir recuperação de TOTP perdido, com validação reforçada de identidade, revogação do fator antigo e novo enrollment.
- Não remover MFA permanentemente como atalho de recuperação.
- Avaliar uma segunda identidade de emergência, individual, protegida e não compartilhada.
- Revogar sessões e fatores comprometidos.
- Registrar responsável, motivo, horário e resultado sem incluir códigos ou tokens.

O código atual reconhece o tipo de callback `recovery`, mas isso não comprova recuperação completa da senha ou do TOTP. A recuperação de segundo fator permanece pendente de especificação, implementação e teste.

## 6. Callback por ambiente

A URL de retorno não deve ser uma constante fixa de preview. Deve ser configurada por ambiente e validada contra uma allowlist explícita. O Supabase Auth deve aceitar somente a URL HTTPS exata de cada ambiente autorizado. Não aceitar redirect arbitrário, wildcard amplo ou domínio de produção no ambiente de teste.

## 7. Checklist de homologação

- [ ] Convite controlado e identidade correta.
- [ ] Link expirado, reutilizado e inválido tratados com segurança.
- [ ] Cadastro TOTP e validação AAL2.
- [ ] Login por senha e TOTP.
- [ ] Operações privilegiadas verificam AAL2 e papel no servidor.
- [ ] Recuperação de senha testada.
- [ ] Recuperação de TOTP testada sem desabilitar MFA permanentemente.
- [ ] Revogação de sessão e fator testada.
- [ ] Callback por ambiente e allowlist testados.
- [ ] Auditoria sem segredos validada.
- [ ] Nenhum segredo privilegiado exposto no frontend.

## 8. Limites

Este documento não envia convites, cria identidades, altera MFA, configura Auth, modifica variáveis ou publica a aplicação. A homologação deve ocorrer somente no ambiente de teste, com autorização específica. O Central OS oficial e o Ovos Harmonia não fazem parte deste escopo.
