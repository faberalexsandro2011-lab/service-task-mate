import { useEffect, useMemo, useState } from "react";
import { createFileRoute } from "@tanstack/react-router";
import { createClient } from "@supabase/supabase-js";
import { KeyRound, ShieldCheck } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { resetPlatformAdminTotp } from "@/lib/admin-mfa-recovery.functions";

const ADMIN_EMAIL = "faber.alexsandro2011@gmail.com";
const ADMIN_AUTH_CALLBACK = "https://service-task-mate-git-feature-comercial-mult-5d6bdb-alexsandro5.vercel.app/admin-auth";

function createControlAuthClient() {
  const env = import.meta.env as Record<string, string | undefined>;
  const url = env.VITE_SAAS_CONTROL_SUPABASE_URL;
  const key = env.VITE_SAAS_CONTROL_SUPABASE_PUBLISHABLE_KEY;

  if (!url || !key) return null;

  return createClient(url, key, {
    auth: {
      persistSession: true,
      autoRefreshToken: true,
      detectSessionInUrl: false,
    },
  });
}

export const Route = createFileRoute("/admin-auth")({
  head: () => ({
    meta: [
      { title: "Ativação do administrador — Central OS SaaS" },
      { name: "robots", content: "noindex,nofollow" },
    ],
  }),
  component: AdminAuthCallback,
});

function AdminAuthCallback() {
  const client = useMemo(() => createControlAuthClient(), []);
  const [status, setStatus] = useState<"loading" | "ready" | "error" | "saved" | "mfa-setup" | "mfa-verify" | "mfa-enabled">("loading");
  const [message, setMessage] = useState("Validando o convite...");
  const [email, setEmail] = useState("");
  const [recoveryTokenHash, setRecoveryTokenHash] = useState("");
  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [resumePassword, setResumePassword] = useState("");
  const [showResumeLogin, setShowResumeLogin] = useState(false);
  const [busy, setBusy] = useState(false);
  const [factorId, setFactorId] = useState("");
  const [challengeId, setChallengeId] = useState("");
  const [qrCode, setQrCode] = useState("");
  const [totpSecret, setTotpSecret] = useState("");
  const [mfaCode, setMfaCode] = useState("");

  useEffect(() => {
    let active = true;

    async function validateInvite() {
      if (!client) {
        setStatus("error");
        setMessage("A conexão isolada do SaaS ainda não foi configurada neste ambiente. Nenhuma conexão operacional foi utilizada.");
        return;
      }

      const url = new URL(window.location.href);
      const tokenHash = url.searchParams.get("token_hash");
      const type = url.searchParams.get("type");
      const code = url.searchParams.get("code");
      const hashParams = new URLSearchParams(url.hash.replace(/^#/, ""));
      const accessToken = hashParams.get("access_token");
      const refreshToken = hashParams.get("refresh_token");
      const hashType = hashParams.get("type");
      const isRecovery = type === "recovery" || hashType === "recovery" || url.searchParams.get("flow") === "recovery";

      // Recovery links must carry the one-time token hash so the server can
      // consume and validate it before changing the password or removing MFA.
      if (isRecovery) {
        if (!tokenHash || type !== "recovery") {
          if (active) {
            setStatus("error");
            setMessage("O link chegou sem o token de recuperação seguro. Nenhuma alteração foi feita. O modelo de e-mail precisa encaminhar token_hash e type=recovery para esta página.");
          }
          return;
        }
        if (active) {
          setRecoveryTokenHash(tokenHash);
          setEmail(ADMIN_EMAIL);
          window.history.replaceState({}, document.title, window.location.pathname);
          setStatus("ready");
          setMessage("Link recebido. Ao confirmar a nova senha, o servidor validará o token de recuperação antes de alterar a conta.");
        }
        return;
      }

      let authError: Error | null = null;

      // Supabase magic links may return credentials in the URL fragment.
      // This client disables automatic URL detection, so restore that session explicitly.
      if (accessToken && refreshToken && (!hashType || hashType === "magiclink" || hashType === "invite" || hashType === "recovery")) {
        const { error } = await client.auth.setSession({
          access_token: accessToken,
          refresh_token: refreshToken,
        });
        authError = error;
      } else if (tokenHash && (type === "invite" || type === "recovery" || type === "email" || type === "magiclink")) {
        const { error } = await client.auth.verifyOtp({
          token_hash: tokenHash,
          type: type as "invite" | "recovery" | "email" | "magiclink",
        });
        authError = error;
      } else if (code) {
        const { error } = await client.auth.exchangeCodeForSession(code);
        authError = error;
      } else {
        const { data } = await client.auth.getSession();
        if (!data.session) {
          if (active) {
            setStatus("error");
            setShowResumeLogin(true);
            setMessage("A sessão de ativação não está aberta. Entre com a senha já cadastrada para continuar, sem solicitar outro convite.");
          }
          return;
        }
      }

      if (authError) {
        if (active) {
          setStatus("error");
          setShowResumeLogin(true);
          setMessage("Não foi possível validar a sessão do convite. Você pode retomar com a senha já cadastrada, sem redefini-la.");
        }
        return;
      }

      const { data: userData, error: userError } = await client.auth.getUser();
      const userEmail = userData.user?.email?.toLowerCase() ?? "";

      if (userError || userEmail !== ADMIN_EMAIL) {
        await client.auth.signOut();
        if (active) {
          setStatus("error");
          setMessage("Este convite não pertence à identidade de administrador autorizada.");
        }
        return;
      }

      if (isRecovery) {
        if (active) {
          setEmail(userEmail);
          window.history.replaceState({}, document.title, window.location.pathname);
          setStatus("ready");
          setMessage("Link de recuperação validado. Defina uma nova senha para a conta administrativa.");
        }
        return;
      }

      const { data: factorData, error: factorError } = await client.auth.mfa.listFactors();
      if (factorError) {
        if (active) { setStatus("error"); setMessage("Não foi possível consultar a configuração do autenticador. Tente novamente."); }
        return;
      }

      const verifiedFactor = factorData.totp?.find((factor) => factor.status === "verified");
      if (active) {
        setEmail(userEmail);
        window.history.replaceState({}, document.title, window.location.pathname);
      }

      if (verifiedFactor) {
        const challenge = await client.auth.mfa.challenge({ factorId: verifiedFactor.id });
        if (challenge.error) {
          if (active) { setStatus("error"); setMessage("Existe um autenticador cadastrado, mas não foi possível iniciar a verificação. Tente novamente."); }
          return;
        }
        if (active) {
          setFactorId(verifiedFactor.id);
          setChallengeId(challenge.data.id);
          setStatus("mfa-verify");
          setMessage("A conta já possui autenticador. Informe o código atual para concluir a ativação.");
        }
      } else if (active) {
        setStatus("mfa-setup");
        setMessage("A senha já está definida. Continue configurando o autenticador; não é necessário definir outra senha.");
      }
    }

    void validateInvite();
    return () => {
      active = false;
    };
  }, [client]);

  async function resumeActivation(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!client) return;

    setBusy(true);
    setMessage("Validando a conta administrativa...");
    const result = await client.auth.signInWithPassword({
      email: ADMIN_EMAIL,
      password: resumePassword,
    });

    if (result.error || result.data.user?.email?.toLowerCase() !== ADMIN_EMAIL) {
      await client.auth.signOut();
      setBusy(false);
      setMessage("Não foi possível entrar com a senha cadastrada. Confira os dados e tente novamente.");
      return;
    }

    setResumePassword("");
    setEmail(ADMIN_EMAIL);
    const { data: factors, error: factorError } = await client.auth.mfa.listFactors();
    if (factorError) {
      setBusy(false);
      setMessage("A conta foi autenticada, mas não foi possível consultar o autenticador. Tente novamente.");
      return;
    }

    const verifiedFactor = factors.totp?.find((factor) => factor.status === "verified");
    if (verifiedFactor) {
      const challenge = await client.auth.mfa.challenge({ factorId: verifiedFactor.id });
      setBusy(false);
      if (challenge.error) {
        setMessage("Não foi possível iniciar a verificação do autenticador existente.");
        return;
      }
      setFactorId(verifiedFactor.id);
      setChallengeId(challenge.data.id);
      setStatus("mfa-verify");
      setMessage("Informe o código do autenticador já cadastrado.");
      return;
    }

    setBusy(false);
    setStatus("mfa-setup");
    setMessage("Senha validada. Configure agora o aplicativo autenticador; sua senha não será alterada.");
  }

  async function requestActivationLink() {
    if (!client) {
      setMessage("Conexão do projeto isolado indisponível neste carregamento. Atualize a página; nenhuma conta foi alterada.");
      return;
    }

    setBusy(true);
    setMessage("Solicitando link de ativação...");
    try {
      const { error } = await client.auth.resetPasswordForEmail(ADMIN_EMAIL, {
        redirectTo: ADMIN_AUTH_CALLBACK,
      });

      setMessage(error
        ? `Falha ao solicitar o link: ${error.message}`
        : "Solicitação concluída. Verifique a caixa de entrada e o spam do e-mail autorizado.");
    } catch (error) {
      const detail = error instanceof Error ? error.message : "erro inesperado";
      setMessage(`Não foi possível concluir a solicitação: ${detail}`);
    } finally {
      setBusy(false);
    }
  }

  async function savePassword(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!client) return;

    if (password.length < 12) {
      setMessage("Use uma senha com pelo menos 12 caracteres.");
      return;
    }
    if (password !== confirmPassword) {
      setMessage("As senhas não conferem.");
      return;
    }

    if (!recoveryTokenHash) {
      setMessage("Token de recuperação ausente ou expirado. Solicite um novo link quando o limite de envio permitir.");
      return;
    }

    setBusy(true);
    const recovery = await resetPlatformAdminTotp({ data: { tokenHash: recoveryTokenHash, password } });
    setBusy(false);
    if (!recovery.ok) {
      setMessage(`Não foi possível concluir a recuperação: ${recovery.error}. Nenhuma remoção de MFA foi confirmada.`);
      return;
    }

    setPassword("");
    setConfirmPassword("");
    setRecoveryTokenHash("");
    setStatus("saved");
    setMessage("Senha atualizada e autenticador antigo removido após validação do link de recuperação. Entre novamente para cadastrar o novo autenticador.");
  }

  async function enrollMfa() {
    if (!client) return;
    setBusy(true);
    const result = await client.auth.mfa.enroll({ factorType: "totp", friendlyName: `Central OS SaaS - Administrador ${Date.now()}` });
    if (result.error) { setBusy(false); setMessage("Não foi possível preparar o autenticador. Tente novamente."); return; }
    setFactorId(result.data.id);
    setQrCode(result.data.totp.qr_code);
    setTotpSecret(result.data.totp.secret);
    const challenge = await client.auth.mfa.challenge({ factorId: result.data.id });
    setBusy(false);
    if (challenge.error) { setMessage("Não foi possível iniciar a verificação do autenticador."); return; }
    setChallengeId(challenge.data.id);
    setMessage("Escaneie o QR Code e informe o código atual do autenticador.");
  }

  async function verifyExistingMfa(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!client || !factorId || !challengeId || !/^\d{6,8}$/.test(mfaCode)) {
      setMessage("Informe o código numérico do autenticador.");
      return;
    }
    setBusy(true);
    const result = await client.auth.mfa.verify({ factorId, challengeId, code: mfaCode });
    const assurance = result.error ? null : await client.auth.mfa.getAuthenticatorAssuranceLevel();
    setBusy(false);
    if (result.error || assurance?.data.currentLevel !== "aal2") {
      setMfaCode("");
      setMessage("Código inválido ou expirado. Confira o aplicativo e tente novamente.");
      return;
    }
    setMfaCode("");
    setStatus("mfa-enabled");
    setMessage("Autenticador verificado. A sessão atingiu o nível de segurança AAL2.");
  }

  async function verifyMfa(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!client || !factorId || !challengeId) return;
    if (!/^\d{6,8}$/.test(mfaCode)) { setMessage("Informe o código numérico do autenticador."); return; }
    setBusy(true);
    const result = await client.auth.mfa.verify({ factorId, challengeId, code: mfaCode });
    const assurance = result.error ? null : await client.auth.mfa.getAuthenticatorAssuranceLevel();
    setBusy(false);
    if (result.error || assurance?.data.currentLevel !== "aal2") { setMessage("Não foi possível confirmar o MFA. Confira o código e tente novamente."); return; }
    setMfaCode(""); setQrCode(""); setTotpSecret(""); setStatus("mfa-enabled");
    setMessage("MFA ativado e verificado nesta sessão.");
  }

  return (
    <main className="flex min-h-screen items-center justify-center bg-background px-4 py-10">
      <section className="w-full max-w-md rounded-xl border bg-card p-6 shadow-sm sm:p-8">
        <div className="mb-6 flex size-12 items-center justify-center rounded-xl bg-primary/10 text-primary">
          {status === "saved" || status === "mfa-enabled" ? <ShieldCheck className="size-6" /> : <KeyRound className="size-6" />}
        </div>
        <p className="text-sm font-semibold text-primary">Central OS · Administração SaaS</p>
        <h1 className="mt-2 text-2xl font-bold tracking-tight">Ativação do administrador</h1>
        <p className="mt-2 text-sm text-muted-foreground">
          Acesso restrito à identidade administrativa previamente autorizada.
        </p>

        {status === "loading" && (
          <p role="status" className="mt-6 rounded-md bg-muted p-3 text-sm">{message}</p>
        )}

        {status === "error" && (
          <div className="mt-6 grid gap-3">
            <div role="alert" className="rounded-md border border-destructive/30 bg-destructive/5 p-3 text-sm text-destructive">
              {message}
            </div>
            {showResumeLogin && (
              <form onSubmit={resumeActivation} className="grid gap-3 rounded-md border p-3">
                <Label htmlFor="resume-admin-password">Senha já cadastrada</Label>
                <Input id="resume-admin-password" type="password" autoComplete="current-password" required value={resumePassword} onChange={(event) => setResumePassword(event.target.value)} />
                <Button type="submit" disabled={busy} className="w-full">{busy ? "Validando..." : "Continuar ativação"}</Button>
              </form>
            )}
            <Button type="button" variant="outline" disabled={busy} onClick={requestActivationLink} className="w-full">
              {busy ? "Enviando..." : "Enviar link de ativação"}
            </Button>
            <p role="status" aria-live="polite" className="text-sm text-muted-foreground">{message}</p>
            <p className="text-xs text-muted-foreground">A retomada usa a senha já cadastrada e não cria outra conta nem redefine a senha.</p>
          </div>
        )}

        {status === "ready" && (
          <form onSubmit={savePassword} className="mt-6 grid gap-4">
            <div className="grid gap-1.5">
              <Label htmlFor="admin-email">E-mail autorizado</Label>
              <Input id="admin-email" value={email} readOnly />
            </div>
            <div className="grid gap-1.5">
              <Label htmlFor="admin-password">Nova senha</Label>
              <Input id="admin-password" type="password" autoComplete="new-password" minLength={12} required value={password} onChange={(event) => setPassword(event.target.value)} />
            </div>
            <div className="grid gap-1.5">
              <Label htmlFor="admin-password-confirm">Confirmar senha</Label>
              <Input id="admin-password-confirm" type="password" autoComplete="new-password" minLength={12} required value={confirmPassword} onChange={(event) => setConfirmPassword(event.target.value)} />
            </div>
            <p className="text-xs text-muted-foreground">Use pelo menos 12 caracteres. Não compartilhe sua senha ou códigos de autenticação.</p>
            <Button type="submit" disabled={busy} className="w-full">{busy ? "Salvando..." : "Definir senha"}</Button>
            <p role="status" className="text-sm text-muted-foreground">{message}</p>
          </form>
        )}

        {status === "saved" && (
          <div className="mt-6 rounded-md border bg-muted/40 p-4 text-sm">
            <p className="font-medium">Senha cadastrada com sucesso.</p>
            <p className="mt-1 text-muted-foreground">{message}</p>
            <Button type="button" className="mt-4 w-full" onClick={() => { window.location.assign("/admin-login"); }}>Ir para o acesso administrativo</Button>
          </div>
        )}

        {status === "mfa-verify" && (
          <form onSubmit={verifyExistingMfa} className="mt-6 grid gap-3">
            <p className="text-sm text-muted-foreground">A conta já possui um autenticador TOTP verificado. Use o aplicativo autenticador existente.</p>
            <Label htmlFor="existing-mfa-code">Código de verificação</Label>
            <Input id="existing-mfa-code" inputMode="numeric" autoComplete="one-time-code" maxLength={8} placeholder="000000" required value={mfaCode} onChange={(event) => setMfaCode(event.target.value.replace(/[^0-9]/g, ""))} />
            <Button type="submit" disabled={busy} className="w-full">{busy ? "Verificando..." : "Verificar autenticador"}</Button>
            <p role="status" className="text-sm text-muted-foreground">{message}</p>
          </form>
        )}

        {status === "mfa-setup" && (
          <div className="mt-6 grid gap-4">
            <p className="text-sm text-muted-foreground">Abra o Google Authenticator, Microsoft Authenticator ou outro app TOTP.</p>
            {!qrCode ? (
              <Button type="button" disabled={busy} onClick={enrollMfa} className="w-full">{busy ? "Preparando..." : "Gerar QR Code do autenticador"}</Button>
            ) : (
              <>
                <div className="grid justify-items-center gap-3 rounded-md border p-4">
                  <img src={qrCode} alt="QR Code do autenticador" className="h-52 w-52" />
                  <div className="w-full grid gap-1"><Label htmlFor="totp-secret">Chave manual (mantenha em segredo)</Label><Input id="totp-secret" value={totpSecret} readOnly /></div>
                </div>
                <form onSubmit={verifyMfa} className="grid gap-3">
                  <Label htmlFor="mfa-code">Código de verificação</Label>
                  <Input id="mfa-code" inputMode="numeric" autoComplete="one-time-code" maxLength={8} placeholder="000000" required value={mfaCode} onChange={(event) => setMfaCode(event.target.value.replace(/[^0-9]/g, ""))} />
                  <Button type="submit" disabled={busy} className="w-full">{busy ? "Verificando..." : "Confirmar e ativar MFA"}</Button>
                </form>
              </>
            )}
            <p role="status" className="text-sm text-muted-foreground">{message}</p>
          </div>
        )}

        {status === "mfa-enabled" && (
          <div className="mt-6 rounded-md border bg-muted/40 p-4 text-sm">
            <p className="font-medium">MFA ativado e verificado.</p>
            <p className="mt-1 text-muted-foreground">{message}</p>
            <p className="mt-3 text-xs text-muted-foreground">A exigência de MFA em todos os acessos ainda depende da integração do desafio no fluxo de login do painel.</p>
          </div>
        )}

        <p className="mt-8 border-t pt-4 text-xs text-muted-foreground">
          Ambiente isolado de testes. Esta página não acessa bancos de empresas clientes nem o Central OS operacional.
        </p>
      </section>
    </main>
  );
}
