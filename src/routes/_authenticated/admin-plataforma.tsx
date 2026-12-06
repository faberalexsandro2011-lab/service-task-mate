import { useEffect, useState } from "react";
import { createFileRoute, useNavigate } from "@tanstack/react-router";
import { Building2, LogOut, ShieldCheck, Users, CreditCard, ScrollText, Database } from "lucide-react";
import { supabase } from "@/integrations/supabase/client";
import { Button } from "@/components/ui/button";

export const Route = createFileRoute("/_authenticated/admin-plataforma")({
  head: () => ({ meta: [{ title: "Administração da Plataforma — Central OS" }, { name: "description", content: "Administração geral do Central OS SaaS." }] }),
  component: AdminPlataforma,
});

function AdminPlataforma() {
  const navigate = useNavigate();
  const [email, setEmail] = useState("");
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    let active = true;
    async function loadAdmin() {
      const [{ data: authData }, { data: allowed, error }] = await Promise.all([supabase.auth.getUser(), supabase.rpc("is_platform_admin")]);
      if (!active) return;
      if (error || allowed !== true || !authData.user) {
        await supabase.auth.signOut();
        await navigate({ to: "/", replace: true });
        return;
      }
      setEmail(authData.user.email ?? "");
      setLoading(false);
    }
    void loadAdmin();
    return () => { active = false; };
  }, [navigate]);

  async function handleSignOut() {
    await supabase.auth.signOut();
    await navigate({ to: "/", replace: true });
  }

  const modules = [
    { title: "Empresas", detail: "Cadastro e gestão de clientes SaaS", icon: Building2, path: "/admin-empresas" },
    { title: "Usuários", detail: "Contas e permissões da plataforma", icon: Users, path: "/admin-usuarios" },
    { title: "Planos e assinaturas", detail: "Configuração comercial e cobrança", icon: CreditCard, path: "/admin-planos" },
    { title: "Instâncias e provisionamento", detail: "Projetos e ambientes das empresas", icon: Database, path: "/admin-instancias" },
    { title: "Auditoria", detail: "Histórico de ações administrativas", icon: ScrollText, path: "/admin-auditoria" },
  ];

  return (
    <div className="min-h-screen bg-muted/30">
      <header className="border-b bg-background">
        <div className="mx-auto flex max-w-6xl items-center justify-between gap-4 px-5 py-4">
          <div className="flex items-center gap-3">
            <div className="grid size-11 place-items-center rounded-xl bg-primary text-primary-foreground"><ShieldCheck className="size-6" /></div>
            <div><p className="text-lg font-bold">Central OS</p><p className="text-xs text-muted-foreground">Administração da Plataforma SaaS</p></div>
          </div>
          <Button variant="outline" onClick={handleSignOut}><LogOut className="mr-2 size-4" /> Sair</Button>
        </div>
      </header>
      <main className="mx-auto max-w-6xl px-5 py-10">
        <div className="mb-8">
          <p className="text-sm font-medium text-primary">Área administrativa</p>
          <h1 className="mt-2 text-3xl font-bold tracking-tight">Administração da Plataforma</h1>
          <p className="mt-2 text-muted-foreground">Controle central do ambiente Central OS SaaS.</p>
        </div>
        <section className="rounded-2xl border bg-card p-6 shadow-sm">
          <div className="flex items-start gap-4">
            <div className="rounded-xl bg-primary/10 p-3 text-primary"><ShieldCheck className="size-7" /></div>
            <div className="min-w-0">
              <h2 className="text-lg font-semibold">Acesso de administrador confirmado</h2>
              <p className="mt-1 text-sm text-muted-foreground">{loading ? "Validando sua conta..." : email}</p>
              <p className="mt-3 text-sm leading-6 text-muted-foreground">Esta conta administra a plataforma. O acesso é independente dos vínculos de empresas e unidades; nenhuma empresa fictícia foi criada.</p>
            </div>
          </div>
        </section>
        <div className="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {modules.map((item) => {
            const Icon = item.icon;
            const enabled = Boolean(item.path);
            return (
              <button type="button" key={item.title} disabled={!enabled} onClick={() => item.path && void navigate({ to: item.path as "/admin-empresas" | "/admin-usuarios" | "/admin-planos" | "/admin-instancias" | "/admin-auditoria" })} className={"rounded-xl border bg-card p-5 text-left transition-colors " + (enabled ? "hover:border-primary/50 hover:bg-muted/40" : "cursor-default opacity-70")}>
                <Icon className="size-6 text-primary" />
                <h3 className="mt-4 font-semibold">{item.title}</h3>
                <p className="mt-1 text-sm text-muted-foreground">{item.detail}</p>
                <p className="mt-4 text-xs font-medium text-primary">{enabled ? "Abrir módulo →" : "Módulo em preparação"}</p>
              </button>
            );
          })}
        </div>
      </main>
    </div>
  );
}
