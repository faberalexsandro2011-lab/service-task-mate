import { useEffect, useMemo, useState } from "react";
import { createFileRoute, useNavigate } from "@tanstack/react-router";
import { ArrowLeft, Building2, CircleAlert, Pencil, Plus, Search, ShieldCheck } from "lucide-react";
import { supabase } from "@/integrations/supabase/client";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { toast } from "sonner";

type Empresa = {
  id: string;
  nome_legal: string;
  nome_exibicao: string;
  slug: string;
  documento_fiscal: string | null;
  email_administrativo: string;
  status: "ativa" | "suspensa" | "encerrada" | "provisionando";
  created_at: string;
  updated_at: string;
};

type EmpresaForm = {
  nome_legal: string;
  nome_exibicao: string;
  slug: string;
  documento_fiscal: string;
  email_administrativo: string;
  status: Empresa["status"];
};

const emptyForm: EmpresaForm = {
  nome_legal: "",
  nome_exibicao: "",
  slug: "",
  documento_fiscal: "",
  email_administrativo: "",
  status: "provisionando",
};

const statusLabel: Record<Empresa["status"], string> = {
  ativa: "Ativa",
  suspensa: "Suspensa",
  encerrada: "Encerrada",
  provisionando: "Em configuração",
};

function makeSlug(value: string) {
  return value.normalize("NFD").replace(/[\u0300-\u036f]/g, "").toLowerCase()
    .trim().replace(/[^a-z0-9]+/g, "-").replace(/^-+|-+$/g, "");
}

export const Route = createFileRoute("/_authenticated/admin-empresas")({
  head: () => ({
    meta: [
      { title: "Empresas — Administração Central OS" },
      { name: "description", content: "Cadastro e gestão das empresas clientes do Central OS SaaS." },
    ],
  }),
  component: EmpresasAdmin,
});

function EmpresasAdmin() {
  const navigate = useNavigate();
  const [items, setItems] = useState<Empresa[]>([]);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [search, setSearch] = useState("");
  const [formOpen, setFormOpen] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [form, setForm] = useState<EmpresaForm>(emptyForm);

  async function loadCompanies() {
    setLoading(true);
    const [{ data: authData }, { data: allowed, error: accessError }] = await Promise.all([
      supabase.auth.getUser(),
      supabase.rpc("is_platform_admin"),
    ]);
    if (accessError || allowed !== true || !authData.user) {
      await navigate({ to: "/", replace: true });
      return;
    }
    const { data, error } = await supabase
      .from("empresas")
      .select("id,nome_legal,nome_exibicao,slug,documento_fiscal,email_administrativo,status,created_at,updated_at")
      .order("created_at", { ascending: false });
    if (error) {
      toast.error("Não foi possível carregar as empresas. Verifique o acesso e tente novamente.");
      setItems([]);
    } else {
      setItems((data ?? []) as Empresa[]);
    }
    setLoading(false);
  }

  useEffect(() => { void loadCompanies(); }, []);

  const filtered = useMemo(() => {
    const term = search.trim().toLocaleLowerCase("pt-BR");
    if (!term) return items;
    return items.filter((item) =>
      [item.nome_legal, item.nome_exibicao, item.slug, item.documento_fiscal ?? "", item.email_administrativo]
        .some((value) => value.toLocaleLowerCase("pt-BR").includes(term)),
    );
  }, [items, search]);

  function startNew() {
    setEditingId(null);
    setForm(emptyForm);
    setFormOpen(true);
  }

  function startEdit(item: Empresa) {
    setEditingId(item.id);
    setForm({
      nome_legal: item.nome_legal,
      nome_exibicao: item.nome_exibicao,
      slug: item.slug,
      documento_fiscal: item.documento_fiscal ?? "",
      email_administrativo: item.email_administrativo,
      status: item.status,
    });
    setFormOpen(true);
  }

  async function saveCompany(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const nomeLegal = form.nome_legal.trim();
    const nomeExibicao = form.nome_exibicao.trim() || nomeLegal;
    const slug = makeSlug(form.slug || nomeExibicao);
    const email = form.email_administrativo.trim().toLowerCase();
    if (!nomeLegal || !slug || !email) {
      toast.error("Preencha razão social, identificador e e-mail administrativo.");
      return;
    }
    setSaving(true);
    const payload = {
      nome_legal: nomeLegal,
      nome_exibicao: nomeExibicao,
      slug,
      documento_fiscal: form.documento_fiscal.trim() || null,
      email_administrativo: email,
      status: form.status,
    };
    const { data: authData } = await supabase.auth.getUser();
    const result = editingId
      ? await supabase.from("empresas").update(payload).eq("id", editingId)
      : authData.user
        ? await supabase.rpc("saas_admin_salvar_empresa", {
            p_payload: payload,
            p_ator_id: authData.user.id,
          })
        : { error: new Error("Sessão expirada. Entre novamente.") };
    setSaving(false);
    if (result.error) {
      const message = result.error.code === "23505"
        ? "Este identificador já está sendo usado por outra empresa."
        : result.error.code === "23514"
          ? "Confira os dados informados e o formato do identificador."
          : "Não foi possível salvar a empresa. Verifique os dados e tente novamente.";
      toast.error(message);
      return;
    }
    toast.success(editingId ? "Empresa atualizada." : "Empresa cadastrada.");
    setFormOpen(false);
    setEditingId(null);
    setForm(emptyForm);
    await loadCompanies();
  }

  return (
    <div className="min-h-screen bg-muted/30">
      <header className="border-b bg-background">
        <div className="mx-auto flex max-w-6xl items-center justify-between gap-3 px-5 py-4">
          <div className="flex items-center gap-3">
            <div className="grid size-10 place-items-center rounded-xl bg-primary text-primary-foreground"><Building2 className="size-5" /></div>
            <div><p className="font-bold">Central OS</p><p className="text-xs text-muted-foreground">Administração da Plataforma</p></div>
          </div>
          <Button variant="outline" onClick={() => navigate({ to: "/admin-plataforma" })}><ArrowLeft className="mr-2 size-4" />Painel principal</Button>
        </div>
      </header>

      <main className="mx-auto max-w-6xl px-5 py-8">
        <div className="mb-7 flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <p className="flex items-center gap-2 text-sm font-medium text-primary"><ShieldCheck className="size-4" /> Gestão SaaS</p>
            <h1 className="mt-2 text-3xl font-bold tracking-tight">Empresas</h1>
            <p className="mt-2 text-sm text-muted-foreground">Cadastre e acompanhe as organizações que utilizam o Central OS.</p>
          </div>
          <Button onClick={startNew}><Plus className="mr-2 size-4" />Nova empresa</Button>
        </div>

        <div className="mb-5 grid gap-3 sm:grid-cols-3">
          <div className="rounded-xl border bg-card p-4"><p className="text-sm text-muted-foreground">Total de empresas</p><p className="mt-1 text-2xl font-bold">{items.length}</p></div>
          <div className="rounded-xl border bg-card p-4"><p className="text-sm text-muted-foreground">Ativas</p><p className="mt-1 text-2xl font-bold">{items.filter((item) => item.status === "ativa").length}</p></div>
          <div className="rounded-xl border bg-card p-4"><p className="text-sm text-muted-foreground">Em configuração</p><p className="mt-1 text-2xl font-bold">{items.filter((item) => item.status === "provisionando").length}</p></div>
        </div>

        {formOpen && (
          <section className="mb-6 rounded-2xl border bg-card p-5 shadow-sm">
            <div className="mb-5 flex items-start justify-between gap-3">
              <div><h2 className="text-lg font-semibold">{editingId ? "Editar empresa" : "Cadastrar empresa"}</h2><p className="mt-1 text-sm text-muted-foreground">Os dados identificam a organização dentro da plataforma.</p></div>
              <Button variant="ghost" size="sm" onClick={() => setFormOpen(false)}>Cancelar</Button>
            </div>
            <form onSubmit={saveCompany} className="grid gap-4 sm:grid-cols-2">
              <div className="grid gap-1.5"><Label htmlFor="nome_legal">Razão social *</Label><Input id="nome_legal" value={form.nome_legal} onChange={(e) => setForm({ ...form, nome_legal: e.target.value, slug: form.slug || makeSlug(e.target.value) })} required maxLength={180} /></div>
              <div className="grid gap-1.5"><Label htmlFor="nome_exibicao">Nome de exibição</Label><Input id="nome_exibicao" value={form.nome_exibicao} onChange={(e) => setForm({ ...form, nome_exibicao: e.target.value, slug: form.slug || makeSlug(e.target.value) })} maxLength={120} placeholder="Nome usado no sistema" /></div>
              <div className="grid gap-1.5"><Label htmlFor="slug">Identificador (slug) *</Label><Input id="slug" value={form.slug} onChange={(e) => setForm({ ...form, slug: makeSlug(e.target.value) })} required maxLength={80} placeholder="minha-empresa" /><p className="text-xs text-muted-foreground">Gerado automaticamente; pode ser ajustado.</p></div>
              <div className="grid gap-1.5"><Label htmlFor="documento_fiscal">CNPJ / documento fiscal</Label><Input id="documento_fiscal" value={form.documento_fiscal} onChange={(e) => setForm({ ...form, documento_fiscal: e.target.value })} maxLength={40} /></div>
              <div className="grid gap-1.5"><Label htmlFor="email_administrativo">E-mail administrativo *</Label><Input id="email_administrativo" type="email" value={form.email_administrativo} onChange={(e) => setForm({ ...form, email_administrativo: e.target.value })} required maxLength={254} /></div>
              <div className="grid gap-1.5"><Label htmlFor="status">Situação</Label><select id="status" value={form.status} onChange={(e) => setForm({ ...form, status: e.target.value as Empresa["status"] })} className="h-10 rounded-md border border-input bg-background px-3 text-sm"><option value="provisionando">Em configuração</option><option value="ativa">Ativa</option><option value="suspensa">Suspensa</option><option value="encerrada">Encerrada</option></select></div>
              <div className="flex flex-wrap gap-2 pt-2 sm:col-span-2"><Button type="submit" disabled={saving}>{saving ? "Salvando..." : editingId ? "Salvar alterações" : "Cadastrar empresa"}</Button><Button type="button" variant="outline" onClick={() => setFormOpen(false)}>Cancelar</Button></div>
            </form>
          </section>
        )}

        <section className="overflow-hidden rounded-2xl border bg-card shadow-sm">
          <div className="flex flex-col gap-3 border-b p-4 sm:flex-row sm:items-center sm:justify-between">
            <div><h2 className="font-semibold">Empresas cadastradas</h2><p className="text-xs text-muted-foreground">{filtered.length} resultado(s)</p></div>
            <div className="relative w-full sm:max-w-xs"><Search className="absolute left-3 top-1/2 size-4 -translate-y-1/2 text-muted-foreground" /><Input value={search} onChange={(e) => setSearch(e.target.value)} placeholder="Buscar empresa..." className="pl-9" /></div>
          </div>
          {loading ? <div className="p-10 text-center text-sm text-muted-foreground">Carregando empresas...</div> : filtered.length === 0 ? (
            <div className="flex flex-col items-center px-5 py-12 text-center">
              {items.length === 0 ? <Building2 className="size-9 text-muted-foreground" /> : <Search className="size-9 text-muted-foreground" />}
              <p className="mt-3 font-medium">{items.length === 0 ? "Nenhuma empresa cadastrada" : "Nenhum resultado encontrado"}</p>
              <p className="mt-1 max-w-md text-sm text-muted-foreground">{items.length === 0 ? "Cadastre a primeira organização para iniciar a estrutura multiempresa. Nenhuma empresa foi criada automaticamente." : "Tente buscar por outro nome, identificador ou documento."}</p>
              {items.length === 0 && <Button className="mt-4" onClick={startNew}><Plus className="mr-2 size-4" />Cadastrar primeira empresa</Button>}
            </div>
          ) : (
            <div className="divide-y">
              {filtered.map((item) => (
                <div key={item.id} className="flex flex-col gap-3 p-4 sm:flex-row sm:items-center sm:justify-between">
                  <div className="min-w-0">
                    <div className="flex flex-wrap items-center gap-2"><p className="font-semibold">{item.nome_exibicao || item.nome_legal}</p><span className="rounded-full bg-muted px-2.5 py-1 text-xs">{statusLabel[item.status]}</span></div>
                    <p className="mt-1 text-sm text-muted-foreground">{item.nome_legal}</p>
                    <p className="mt-1 text-xs text-muted-foreground">{item.slug} · {item.email_administrativo}{item.documento_fiscal ? " · " + item.documento_fiscal : ""}</p>
                  </div>
                  <Button variant="outline" size="sm" onClick={() => startEdit(item)}><Pencil className="mr-2 size-4" />Editar</Button>
                </div>
              ))}
            </div>
          )}
        </section>
        <p className="mt-4 flex items-start gap-2 text-xs text-muted-foreground"><CircleAlert className="mt-0.5 size-4 shrink-0" />O cadastro da empresa não cria usuários, unidades ou assinaturas automaticamente. Esses vínculos serão configurados em etapas próprias.</p>
      </main>
    </div>
  );
}
