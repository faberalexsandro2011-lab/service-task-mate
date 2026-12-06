import { useEffect, useMemo, useState } from "react";
import { createFileRoute, useNavigate } from "@tanstack/react-router";
import { ArrowLeft, RefreshCw, ScrollText, Search, ShieldCheck } from "lucide-react";
import { supabase } from "@/integrations/supabase/client";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";

type AuditEvent = {
  id: string;
  ator_id: string | null;
  ator_email: string | null;
  acao: string;
  entidade_tipo: string;
  entidade_id: string | null;
  resultado: string;
  metadados_minimos: Record<string, unknown>;
  ocorrido_em: string;
};

export const Route = createFileRoute("/_authenticated/admin-auditoria")({
  head: () => ({ meta: [{ title: "Auditoria — Administração Central OS" }, { name: "description", content: "Histórico de ações administrativas da plataforma." }] }),
  component: AuditoriaAdmin,
});

const label = (value: string) => value.replaceAll("_", " ").replace(/\b\w/g, (letter) => letter.toUpperCase());
const dateLabel = (value: string) => new Date(value).toLocaleString("pt-BR", { dateStyle: "short", timeStyle: "medium" });

function AuditoriaAdmin() {
  const navigate = useNavigate();
  const [items, setItems] = useState<AuditEvent[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState("");
  const [search, setSearch] = useState("");
  const [action, setAction] = useState("todas");
  const [result, setResult] = useState("todos");

  async function load() {
    setLoading(true);
    setError("");
    const [{ data: authData }, { data: allowed, error: accessError }] = await Promise.all([
      supabase.auth.getUser(),
      supabase.rpc("is_platform_admin"),
    ]);
    if (accessError || allowed !== true || !authData.user) {
      await navigate({ to: "/", replace: true });
      return;
    }
    const response = await supabase.from("auditoria_plataforma").select("*").order("ocorrido_em", { ascending: false }).limit(250);
    if (response.error) {
      setError(response.error.message);
      setItems([]);
    } else {
      setItems((response.data ?? []) as AuditEvent[]);
    }
    setLoading(false);
  }

  useEffect(() => { void load(); }, []);

  const actions = useMemo(() => [...new Set(items.map((item) => item.acao))].sort(), [items]);
  const filtered = useMemo(() => {
    const term = search.trim().toLocaleLowerCase("pt-BR");
    return items.filter((item) => {
      const matchesAction = action === "todas" || item.acao === action;
      const matchesResult = result === "todos" || item.resultado === result;
      const haystack = [item.ator_email, item.acao, item.entidade_tipo, item.entidade_id, item.resultado, JSON.stringify(item.metadados_minimos ?? {})].join(" ").toLocaleLowerCase("pt-BR");
      return matchesAction && matchesResult && (!term || haystack.includes(term));
    });
  }, [items, search, action, result]);

  return (
    <div className="min-h-screen bg-muted/30">
      <header className="border-b bg-background">
        <div className="mx-auto flex max-w-6xl items-center justify-between gap-3 px-5 py-4">
          <div className="flex items-center gap-3">
            <div className="grid size-10 place-items-center rounded-xl bg-primary text-primary-foreground"><ScrollText className="size-5" /></div>
            <div><p className="font-bold">Central OS</p><p className="text-xs text-muted-foreground">Administração da Plataforma</p></div>
          </div>
          <Button variant="outline" onClick={() => navigate({ to: "/admin-plataforma" })}><ArrowLeft className="mr-2 size-4" />Painel principal</Button>
        </div>
      </header>
      <main className="mx-auto max-w-6xl px-5 py-8">
        <div className="mb-7 flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
          <div><p className="flex items-center gap-2 text-sm font-medium text-primary"><ShieldCheck className="size-4" /> Segurança e rastreabilidade</p><h1 className="mt-2 text-3xl font-bold tracking-tight">Auditoria da plataforma</h1><p className="mt-2 text-sm text-muted-foreground">Consulte quem realizou cada ação administrativa, quando ocorreu e o resultado registrado.</p></div>
          <Button variant="outline" onClick={() => void load()} disabled={loading}><RefreshCw className="mr-2 size-4" />{loading ? "Atualizando..." : "Atualizar"}</Button>
        </div>
        <div className="mb-5 grid gap-3 sm:grid-cols-3">
          <div className="rounded-xl border bg-card p-4"><p className="text-sm text-muted-foreground">Eventos carregados</p><p className="mt-1 text-2xl font-bold">{items.length}</p></div>
          <div className="rounded-xl border bg-card p-4"><p className="text-sm text-muted-foreground">Sucesso</p><p className="mt-1 text-2xl font-bold">{items.filter((item) => item.resultado === "sucesso").length}</p></div>
          <div className="rounded-xl border bg-card p-4"><p className="text-sm text-muted-foreground">Com falha</p><p className="mt-1 text-2xl font-bold">{items.filter((item) => item.resultado !== "sucesso").length}</p></div>
        </div>
        <section className="mb-5 grid gap-3 rounded-xl border bg-card p-4 sm:grid-cols-3">
          <div className="grid gap-1.5 sm:col-span-1"><Label>Pesquisar</Label><div className="relative"><Search className="absolute left-3 top-2.5 size-4 text-muted-foreground" /><Input className="pl-9" value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Responsável, ação ou registro" /></div></div>
          <div className="grid gap-1.5"><Label>Ação</Label><select className="h-10 rounded-md border bg-background px-3 text-sm" value={action} onChange={(event) => setAction(event.target.value)}><option value="todas">Todas as ações</option>{actions.map((value) => <option key={value} value={value}>{label(value)}</option>)}</select></div>
          <div className="grid gap-1.5"><Label>Resultado</Label><select className="h-10 rounded-md border bg-background px-3 text-sm" value={result} onChange={(event) => setResult(event.target.value)}><option value="todos">Todos</option><option value="sucesso">Sucesso</option><option value="falha">Falha</option></select></div>
        </section>
        {error && <div className="mb-4 rounded-lg border border-destructive/30 bg-destructive/5 p-4 text-sm text-destructive">Não foi possível carregar a auditoria: {error}</div>}
        <section className="overflow-hidden rounded-xl border bg-card">
          <div className="flex items-center justify-between border-b px-4 py-3"><h2 className="font-semibold">Registro de atividades</h2><span className="text-xs text-muted-foreground">{filtered.length} resultado(s) · até 250 eventos recentes</span></div>
          {loading ? <p className="p-6 text-sm text-muted-foreground">Carregando histórico...</p> : filtered.length === 0 ? <p className="p-6 text-sm text-muted-foreground">Nenhum evento encontrado para os filtros selecionados.</p> : <div className="divide-y">{filtered.map((item) => <article key={item.id} className="p-4">
            <div className="flex flex-col gap-2 sm:flex-row sm:items-start sm:justify-between">
              <div className="min-w-0"><div className="flex flex-wrap items-center gap-2"><span className="font-semibold">{label(item.acao)}</span><span className={"rounded-full px-2 py-0.5 text-xs " + (item.resultado === "sucesso" ? "bg-emerald-100 text-emerald-800" : "bg-amber-100 text-amber-800")}>{label(item.resultado)}</span></div><p className="mt-1 text-sm text-muted-foreground">Responsável: <span className="font-medium text-foreground">{item.ator_email || "E-mail não registrado"}</span></p><p className="mt-1 text-sm text-muted-foreground">Registro: {label(item.entidade_tipo)}{item.entidade_id ? " · " + item.entidade_id : ""}</p></div>
              <time className="shrink-0 text-xs text-muted-foreground">{dateLabel(item.ocorrido_em)}</time>
            </div>
            {Object.keys(item.metadados_minimos ?? {}).length > 0 && <details className="mt-3"><summary className="cursor-pointer text-xs font-medium text-primary">Ver detalhes registrados</summary><pre className="mt-2 overflow-x-auto rounded-lg bg-muted p-3 text-xs">{JSON.stringify(item.metadados_minimos, null, 2)}</pre></details>}
          </article>)}</div>}
        </section>
      </main>
    </div>
  );
}
