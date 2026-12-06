import { useEffect, useState } from "react";
import { createFileRoute, useNavigate } from "@tanstack/react-router";
import { ArrowLeft, Users, Plus, RefreshCw, ShieldCheck } from "lucide-react";
import { supabase } from "@/integrations/supabase/client";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { toast } from "sonner";

type Company = { id: string; nome_exibicao: string; nome_legal: string };
type Member = {
  empresa_id: string; user_id: string; papel_empresa: string; ativo: boolean;
  email: string; nome: string; empresa_nome: string; created_at: string;
};
const roles = [
  { value: "admin_empresa", label: "Administrador da empresa" },
  { value: "gestor", label: "Gestor" },
  { value: "operador", label: "Operador" },
  { value: "consulta", label: "Somente consulta" },
];

export const Route = createFileRoute("/_authenticated/admin-usuarios")({
  head: () => ({ meta: [{ title: "Usuários — Administração Central OS" }] }),
  component: UsuariosAdmin,
});

function UsuariosAdmin() {
  const navigate = useNavigate();
  const [companies, setCompanies] = useState<Company[]>([]);
  const [members, setMembers] = useState<Member[]>([]);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [formOpen, setFormOpen] = useState(false);
  const [empresaId, setEmpresaId] = useState("");
  const [nome, setNome] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [papel, setPapel] = useState("operador");
  const [filterCompany, setFilterCompany] = useState("todas");

  async function load() {
    setLoading(true);
    const { data, error } = await supabase.functions.invoke("saas-admin-usuarios", { body: { action: "list" } });
    if (error || !data?.ok) {
      toast.error(data?.error ?? "Não foi possível carregar os usuários.");
      setMembers([]);
      setCompanies([]);
    } else {
      setMembers((data.users ?? []) as Member[]);
      setCompanies((data.companies ?? []) as Company[]);
      setEmpresaId((current) => current || data.companies?.[0]?.id || "");
    }
    setLoading(false);
  }

  useEffect(() => { void load(); }, []);

  async function createUser(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!empresaId) { toast.error("Cadastre uma empresa antes de criar usuários."); return; }
    setSaving(true);
    const { data, error } = await supabase.functions.invoke("saas-admin-usuarios", {
      body: { action: "create", empresa_id: empresaId, nome, email, password, papel_empresa: papel },
    });
    setSaving(false);
    if (error || !data?.ok) { toast.error(data?.error ?? "Não foi possível criar o usuário."); return; }
    toast.success("Usuário criado e vinculado à empresa.");
    setFormOpen(false); setNome(""); setEmail(""); setPassword(""); setPapel("operador");
    await load();
  }

  async function updateMember(member: Member, patch: { ativo?: boolean; papel_empresa?: string }) {
    const { data, error } = await supabase.functions.invoke("saas-admin-usuarios", {
      body: { action: "update", empresa_id: member.empresa_id, user_id: member.user_id, ...patch },
    });
    if (error || !data?.ok) { toast.error(data?.error ?? "Não foi possível atualizar o usuário."); return; }
    toast.success("Permissões atualizadas.");
    await load();
  }

  const visible = members.filter((m) => filterCompany === "todas" || m.empresa_id === filterCompany);
  return (
    <div className="min-h-screen bg-muted/30">
      <header className="border-b bg-background">
        <div className="mx-auto flex max-w-6xl items-center justify-between gap-3 px-5 py-4">
          <div className="flex items-center gap-3">
            <div className="grid size-10 place-items-center rounded-xl bg-primary text-primary-foreground"><Users className="size-5" /></div>
            <div><p className="font-bold">Central OS</p><p className="text-xs text-muted-foreground">Administração da Plataforma</p></div>
          </div>
          <Button variant="outline" onClick={() => navigate({ to: "/admin-plataforma" })}><ArrowLeft className="mr-2 size-4" />Painel principal</Button>
        </div>
      </header>
      <main className="mx-auto max-w-6xl px-5 py-8">
        <div className="mb-7 flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
          <div><p className="flex items-center gap-2 text-sm font-medium text-primary"><ShieldCheck className="size-4" /> Gestão SaaS</p><h1 className="mt-2 text-3xl font-bold tracking-tight">Usuários</h1><p className="mt-2 text-sm text-muted-foreground">Crie contas e controle o acesso de cada empresa.</p></div>
          <div className="flex gap-2"><Button variant="outline" onClick={() => void load()}><RefreshCw className="mr-2 size-4" />Atualizar</Button><Button onClick={() => setFormOpen(true)} disabled={companies.length === 0}><Plus className="mr-2 size-4" />Novo usuário</Button></div>
        </div>
        <div className="mb-5 grid gap-3 sm:grid-cols-3">
          <div className="rounded-xl border bg-card p-4"><p className="text-sm text-muted-foreground">Vínculos cadastrados</p><p className="mt-1 text-2xl font-bold">{members.length}</p></div>
          <div className="rounded-xl border bg-card p-4"><p className="text-sm text-muted-foreground">Ativos</p><p className="mt-1 text-2xl font-bold">{members.filter((m) => m.ativo).length}</p></div>
          <div className="rounded-xl border bg-card p-4"><p className="text-sm text-muted-foreground">Bloqueados</p><p className="mt-1 text-2xl font-bold">{members.filter((m) => !m.ativo).length}</p></div>
        </div>
        {formOpen && <section className="mb-6 rounded-2xl border bg-card p-5 shadow-sm">
          <div className="mb-5 flex items-start justify-between"><div><h2 className="text-lg font-semibold">Criar usuário</h2><p className="mt-1 text-sm text-muted-foreground">A conta será criada com e-mail e senha e vinculada à empresa selecionada.</p></div><Button variant="ghost" size="sm" onClick={() => setFormOpen(false)}>Cancelar</Button></div>
          <form onSubmit={createUser} className="grid gap-4 sm:grid-cols-2">
            <div className="grid gap-1.5"><Label>Nome completo *</Label><Input value={nome} onChange={(e) => setNome(e.target.value)} required maxLength={120} /></div>
            <div className="grid gap-1.5"><Label>E-mail de acesso *</Label><Input type="email" value={email} onChange={(e) => setEmail(e.target.value)} required maxLength={254} /></div>
            <div className="grid gap-1.5"><Label>Senha inicial *</Label><Input type="password" value={password} onChange={(e) => setPassword(e.target.value)} required minLength={8} maxLength={128} autoComplete="new-password" /><p className="text-xs text-muted-foreground">Mínimo de 8 caracteres.</p></div>
            <div className="grid gap-1.5"><Label>Empresa *</Label><select className="h-10 rounded-md border bg-background px-3 text-sm" value={empresaId} onChange={(e) => setEmpresaId(e.target.value)} required>{companies.map((c) => <option key={c.id} value={c.id}>{c.nome_exibicao || c.nome_legal}</option>)}</select></div>
            <div className="grid gap-1.5"><Label>Perfil de acesso</Label><select className="h-10 rounded-md border bg-background px-3 text-sm" value={papel} onChange={(e) => setPapel(e.target.value)}>{roles.map((r) => <option key={r.value} value={r.value}>{r.label}</option>)}</select></div>
            <div className="flex items-end"><Button type="submit" disabled={saving}>{saving ? "Criando..." : "Criar usuário"}</Button></div>
          </form>
        </section>}
        <section className="overflow-hidden rounded-2xl border bg-card">
          <div className="flex flex-col gap-3 border-b p-4 sm:flex-row sm:items-center sm:justify-between"><h2 className="font-semibold">Contas vinculadas às empresas</h2><select aria-label="Filtrar empresa" className="h-9 rounded-md border bg-background px-3 text-sm" value={filterCompany} onChange={(e) => setFilterCompany(e.target.value)}><option value="todas">Todas as empresas</option>{companies.map((c) => <option key={c.id} value={c.id}>{c.nome_exibicao || c.nome_legal}</option>)}</select></div>
          {loading ? <p className="p-6 text-sm text-muted-foreground">Carregando usuários...</p> : visible.length === 0 ? <div className="p-8 text-center"><Users className="mx-auto size-8 text-muted-foreground" /><p className="mt-3 font-medium">Nenhum usuário vinculado</p><p className="mt-1 text-sm text-muted-foreground">Crie o primeiro usuário para uma empresa.</p></div> : <div className="divide-y">{visible.map((m) => <div key={m.empresa_id + m.user_id} className="grid gap-3 p-4 md:grid-cols-[1fr_1fr_190px_150px] md:items-center"><div><p className="font-medium">{m.nome || "Usuário"}</p><p className="text-sm text-muted-foreground">{m.email}</p></div><div><p className="text-sm">{m.empresa_nome}</p><p className="text-xs text-muted-foreground">{m.ativo ? "Acesso ativo" : "Acesso bloqueado"}</p></div><select aria-label="Perfil do usuário" className="h-9 rounded-md border bg-background px-2 text-sm" value={m.papel_empresa} onChange={(e) => void updateMember(m, { papel_empresa: e.target.value })}>{roles.map((r) => <option key={r.value} value={r.value}>{r.label}</option>)}</select><Button size="sm" variant={m.ativo ? "outline" : "default"} onClick={() => void updateMember(m, { ativo: !m.ativo })}>{m.ativo ? "Bloquear acesso" : "Ativar acesso"}</Button></div>)}</div>}
        </section>
        <p className="mt-4 text-xs text-muted-foreground">O bloqueio remove o acesso à empresa sem excluir a conta de autenticação. Uma mesma conta poderá futuramente ser vinculada a mais de uma empresa.</p>
      </main>
    </div>
  );
}
