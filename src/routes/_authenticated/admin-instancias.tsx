import { useEffect, useMemo, useState } from "react";
import { createFileRoute, useNavigate } from "@tanstack/react-router";
import { ArrowLeft, Database, Plus, RefreshCw, ShieldCheck, Pencil, Activity } from "lucide-react";
import { supabase } from "@/integrations/supabase/client";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { toast } from "sonner";

type Company = { id: string; nome_legal: string; nome_exibicao: string };
type InstanceStatus = "solicitada" | "provisionando" | "ativa" | "erro" | "suspensa" | "encerrada";
type Instance = {
  id: string; empresa_id: string; provedor: string; project_ref: string; project_url: string;
  ambiente: "producao" | "homologacao"; status: InstanceStatus; versao_schema: string | null;
  provisionada_em: string | null; ultimo_health_check_em: string | null;
  empresas?: { nome_exibicao: string | null; nome_legal: string } | null;
};
type ProvisionEvent = { id: string; empresa_id: string; instancia_id: string | null; ator_id: string | null; ator_nome: string | null; tipo: string; status: string; mensagem_segura: string | null; iniciado_em: string; finalizado_em: string | null };
type FormState = { empresa_id: string; provedor: string; project_ref: string; project_url: string; ambiente: "homologacao" | "producao"; status: InstanceStatus; versao_schema: string };
const emptyForm: FormState = { empresa_id: "", provedor: "supabase", project_ref: "", project_url: "", ambiente: "homologacao", status: "solicitada", versao_schema: "" };
const statusLabels: Record<InstanceStatus, string> = { solicitada: "Solicitada", provisionando: "Provisionando", ativa: "Ativa", erro: "Com erro", suspensa: "Suspensa", encerrada: "Encerrada" };
const eventStatus = () => "concluido";

export const Route = createFileRoute("/_authenticated/admin-instancias")({
  head: () => ({ meta: [{ title: "Instâncias — Administração Central OS" }, { name: "description", content: "Gestão de instâncias das empresas Central OS SaaS." }] }),
  component: InstanciasAdmin,
});

function InstanciasAdmin() {
  const navigate = useNavigate();
  const [companies, setCompanies] = useState<Company[]>([]);
  const [items, setItems] = useState<Instance[]>([]);
  const [events, setEvents] = useState<ProvisionEvent[]>([]);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [formOpen, setFormOpen] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [form, setForm] = useState<FormState>(emptyForm);
  const [selectedInstanceId, setSelectedInstanceId] = useState("");

  async function load() {
    setLoading(true);
    const [{ data: authData }, { data: allowed, error: accessError }] = await Promise.all([supabase.auth.getUser(), supabase.rpc("is_platform_admin")]);
    if (accessError || allowed !== true || !authData.user) {
      toast.error("Acesso restrito ao administrador da plataforma.");
      await navigate({ to: "/", replace: true });
      return;
    }
    const [c, i, e] = await Promise.all([
      supabase.from("empresas").select("id,nome_legal,nome_exibicao").order("nome_exibicao"),
      supabase.from("instancias").select("*,empresas(nome_exibicao,nome_legal)").order("created_at", { ascending: false }),
      supabase.from("eventos_provisionamento").select("*").order("iniciado_em", { ascending: false }).limit(100),
    ]);
    const error = c.error || i.error || e.error;
    if (error) {
      toast.error("Não foi possível carregar as instâncias: " + error.message);
      setCompanies([]); setItems([]); setEvents([]);
    } else {
      setCompanies((c.data ?? []) as Company[]);
      setItems((i.data ?? []) as Instance[]);
      setEvents((e.data ?? []) as ProvisionEvent[]);
      setSelectedInstanceId((current) => current || i.data?.[0]?.id || "");
      setForm((current) => ({ ...current, empresa_id: current.empresa_id || c.data?.[0]?.id || "" }));
    }
    setLoading(false);
  }

  useEffect(() => { void load(); }, []);

  const selectedEvents = useMemo(() => events.filter((event) => event.instancia_id === selectedInstanceId), [events, selectedInstanceId]);

  function startNew() {
    setEditingId(null);
    setForm({ ...emptyForm, empresa_id: companies[0]?.id ?? "" });
    setFormOpen(true);
  }

  function startEdit(item: Instance) {
    setEditingId(item.id);
    setForm({
      empresa_id: item.empresa_id, provedor: item.provedor, project_ref: item.project_ref,
      project_url: item.project_url, ambiente: item.ambiente, status: item.status,
      versao_schema: item.versao_schema ?? "",
    });
    setFormOpen(true);
  }

  async function writeEvent(instanceId: string, companyId: string, type: string, status: string, message: string, actorId: string, actorName: string) {
    const now = new Date().toISOString();
    const { error } = await supabase.from("eventos_provisionamento").insert({
      empresa_id: companyId, instancia_id: instanceId, ator_id: actorId, ator_nome: actorName, tipo: type, status,
      idempotency_key: crypto.randomUUID(), tentativa: 1,
      mensagem_segura: message, iniciado_em: now, finalizado_em: now,
    });
    if (error) throw error;
    const { error: auditError } = await supabase.from("auditoria_plataforma").insert({
      ator_id: actorId, acao: type, entidade_tipo: "instancia", entidade_id: instanceId,
      resultado: "sucesso", metadados_minimos: { status, mensagem: message },
    });
    if (auditError) throw auditError;
  }

  async function saveInstance(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!form.empresa_id || !form.project_ref.trim() || !form.project_url.trim()) {
      toast.error("Selecione a empresa e informe a referência e a URL do projeto.");
      return;
    }
    let parsedUrl: URL;
    try { parsedUrl = new URL(form.project_url.trim()); } catch { toast.error("Informe uma URL válida do projeto."); return; }
    if (!["https:", "http:"].includes(parsedUrl.protocol)) { toast.error("A URL do projeto deve usar HTTP ou HTTPS."); return; }
    const { data: authData } = await supabase.auth.getUser();
    if (!authData.user) { toast.error("Sessão expirada. Entre novamente."); return; }
    setSaving(true);
    const previous = editingId ? await supabase.from("instancias").select("status").eq("id", editingId).maybeSingle() : null;\n    if (previous?.error) { setSaving(false); toast.error("Não foi possível verificar os dados anteriores: " + previous.error.message); return; }\n    const previousStatus = previous?.data?.status ?? null;\n    const payload = {
      empresa_id: form.empresa_id, provedor: form.provedor.trim() || "supabase",
      project_ref: form.project_ref.trim(), project_url: form.project_url.trim().replace(/\/$/, ""),
      ambiente: form.ambiente, status: form.status, versao_schema: form.versao_schema.trim() || null,
      provisionada_em: form.status === "ativa" ? new Date().toISOString() : null,
    };
    const result = editingId
      ? await supabase.from("instancias").update(payload).eq("id", editingId).select("id,empresa_id").single()
      : await supabase.from("instancias").insert(payload).select("id,empresa_id").single();
    if (result.error || !result.data) {
      setSaving(false);
      toast.error("Não foi possível salvar a instância: " + (result.error?.message ?? "registro não retornado"));
      return;
    }
    try {
      const metadata = authData.user.user_metadata ?? {};\n      const actorName = String(metadata.full_name || metadata.name || metadata.display_name || authData.user.email || "Administrador");\n      const eventType = !editingId ? "cadastro_instancia" : previousStatus !== form.status ? "alteracao_status_instancia" : "atualizacao_instancia";\n      const eventMessage = eventType === "cadastro_instancia" ? "Instância cadastrada pelo administrador." : eventType === "alteracao_status_instancia" ? `Status alterado de ${statusLabels[previousStatus as InstanceStatus] ?? previousStatus} para ${statusLabels[form.status]}.` : "Dados da instância atualizados pelo administrador.";\n      await writeEvent(result.data.id, result.data.empresa_id, eventType, eventStatus(), eventMessage, authData.user.id, actorName);
    } catch (err) {
      setSaving(false);
      toast.error("A instância foi salva, mas o registro do histórico falhou: " + (err instanceof Error ? err.message : "erro desconhecido"));
      await load();
      return;
    }
    setSaving(false);
    toast.success(editingId ? "Instância atualizada." : "Instância cadastrada.");
    setSelectedInstanceId(result.data.id);
    setFormOpen(false);
    setEditingId(null);
    setForm(emptyForm);
    await load();
  }

  return (
    <div className="min-h-screen bg-muted/30">
      <header className="border-b bg-background"><div className="mx-auto flex max-w-6xl items-center justify-between gap-3 px-5 py-4">
        <div className="flex items-center gap-3"><div className="grid size-10 place-items-center rounded-xl bg-primary text-primary-foreground"><Database className="size-5" /></div><div><p className="font-bold">Central OS</p><p className="text-xs text-muted-foreground">Administração da Plataforma</p></div></div>
        <Button variant="outline" onClick={() => navigate({ to: "/admin-plataforma" })}><ArrowLeft className="mr-2 size-4" />Painel principal</Button>
      </div></header>
      <main className="mx-auto max-w-6xl px-5 py-8">
        <div className="mb-7 flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
          <div><p className="flex items-center gap-2 text-sm font-medium text-primary"><ShieldCheck className="size-4" /> Gestão SaaS</p><h1 className="mt-2 text-3xl font-bold tracking-tight">Instâncias e provisionamento</h1><p className="mt-2 text-sm text-muted-foreground">Associe cada empresa ao seu projeto e acompanhe o histórico de configuração.</p></div>
          <div className="flex flex-wrap gap-2"><Button variant="outline" onClick={() => void load()}><RefreshCw className="mr-2 size-4" />Atualizar</Button><Button onClick={startNew} disabled={!companies.length}><Plus className="mr-2 size-4" />Nova instância</Button></div>
        </div>
        <div className="mb-5 grid gap-3 sm:grid-cols-4">
          <div className="rounded-xl border bg-card p-4"><p className="text-sm text-muted-foreground">Total</p><p className="mt-1 text-2xl font-bold">{items.length}</p></div>
          <div className="rounded-xl border bg-card p-4"><p className="text-sm text-muted-foreground">Ativas</p><p className="mt-1 text-2xl font-bold">{items.filter((i) => i.status === "ativa").length}</p></div>
          <div className="rounded-xl border bg-card p-4"><p className="text-sm text-muted-foreground">Em configuração</p><p className="mt-1 text-2xl font-bold">{items.filter((i) => ["solicitada", "provisionando"].includes(i.status)).length}</p></div>
          <div className="rounded-xl border bg-card p-4"><p className="text-sm text-muted-foreground">Com erro</p><p className="mt-1 text-2xl font-bold">{items.filter((i) => i.status === "erro").length}</p></div>
        </div>
        {formOpen && <section className="mb-6 rounded-2xl border bg-card p-5 shadow-sm">
          <div className="mb-5 flex items-start justify-between"><div><h2 className="text-lg font-semibold">{editingId ? "Editar instância" : "Cadastrar instância"}</h2><p className="mt-1 text-sm text-muted-foreground">Cadastre apenas os dados de identificação. Não informe chaves, senhas ou tokens neste formulário.</p></div><Button variant="ghost" size="sm" onClick={() => setFormOpen(false)}>Cancelar</Button></div>
          <form onSubmit={saveInstance} className="grid gap-4 sm:grid-cols-2">
            <div className="grid gap-1.5"><Label>Empresa *</Label><select className="h-10 rounded-md border bg-background px-3 text-sm" value={form.empresa_id} onChange={(e) => setForm({ ...form, empresa_id: e.target.value })} required>{companies.map((c) => <option key={c.id} value={c.id}>{c.nome_exibicao || c.nome_legal}</option>)}</select></div>
            <div className="grid gap-1.5"><Label>Provedor</Label><Input value={form.provedor} onChange={(e) => setForm({ ...form, provedor: e.target.value })} required maxLength={60} /></div>
            <div className="grid gap-1.5"><Label>Referência do projeto *</Label><Input value={form.project_ref} onChange={(e) => setForm({ ...form, project_ref: e.target.value })} required maxLength={120} placeholder="identificador-do-projeto" /></div>
            <div className="grid gap-1.5"><Label>URL do projeto *</Label><Input type="url" value={form.project_url} onChange={(e) => setForm({ ...form, project_url: e.target.value })} required maxLength={500} placeholder="https://...supabase.co" /></div>
            <div className="grid gap-1.5"><Label>Ambiente</Label><select className="h-10 rounded-md border bg-background px-3 text-sm" value={form.ambiente} onChange={(e) => setForm({ ...form, ambiente: e.target.value as FormState["ambiente"] })}><option value="homologacao">Homologação</option><option value="producao">Produção</option></select></div>
            <div className="grid gap-1.5"><Label>Status</Label><select className="h-10 rounded-md border bg-background px-3 text-sm" value={form.status} onChange={(e) => setForm({ ...form, status: e.target.value as InstanceStatus })}>{Object.entries(statusLabels).map(([value, label]) => <option key={value} value={value}>{label}</option>)}</select></div>
            <div className="grid gap-1.5 sm:col-span-2"><Label>Versão do esquema (opcional)</Label><Input value={form.versao_schema} onChange={(e) => setForm({ ...form, versao_schema: e.target.value })} maxLength={80} placeholder="Ex.: 2026.12.1" /></div>
            <div className="sm:col-span-2"><Button type="submit" disabled={saving}>{saving ? "Salvando..." : editingId ? "Salvar alterações" : "Cadastrar instância"}</Button></div>
          </form>
        </section>}
        <section className="overflow-hidden rounded-2xl border bg-card shadow-sm">
          <div className="border-b p-4"><h2 className="font-semibold">Instâncias cadastradas</h2><p className="text-xs text-muted-foreground">{items.length} registro(s)</p></div>
          {loading ? <p className="p-8 text-center text-sm text-muted-foreground">Carregando instâncias...</p> : items.length === 0 ? <div className="px-5 py-12 text-center"><Database className="mx-auto size-9 text-muted-foreground" /><p className="mt-3 font-medium">Nenhuma instância cadastrada</p><p className="mt-1 text-sm text-muted-foreground">O cadastro de uma instância registra a conexão lógica; não cria nem provisiona um projeto Supabase automaticamente.</p></div> : <div className="divide-y">{items.map((item) => <div key={item.id} className="grid gap-3 p-4 md:grid-cols-[1fr_1fr_auto] md:items-center">
            <div className="min-w-0"><p className="font-semibold">{item.empresas?.nome_exibicao || item.empresas?.nome_legal || "Empresa"}</p><p className="mt-1 text-xs text-muted-foreground">{item.provedor} · {item.project_ref}</p><a className="break-all text-xs text-primary underline" href={item.project_url} target="_blank" rel="noreferrer">{item.project_url}</a></div>
            <div className="flex flex-wrap items-center gap-2 text-xs"><span className="rounded-full bg-muted px-2.5 py-1">{item.ambiente === "producao" ? "Produção" : "Homologação"}</span><span className={"rounded-full px-2.5 py-1 " + (item.status === "ativa" ? "bg-emerald-100 text-emerald-800" : item.status === "erro" ? "bg-red-100 text-red-800" : "bg-muted")}>{statusLabels[item.status]}</span><span className="text-muted-foreground">Schema: {item.versao_schema || "—"}</span></div>
            <div className="flex flex-wrap gap-2"><Button size="sm" variant="outline" onClick={() => setSelectedInstanceId(item.id)}><Activity className="mr-1 size-4" />Histórico</Button><Button size="sm" variant="outline" onClick={() => startEdit(item)}><Pencil className="mr-1 size-4" />Editar</Button></div>
          </div>)}</div>}
        </section>
        <section className="mt-6 overflow-hidden rounded-2xl border bg-card shadow-sm">
          <div className="border-b p-4"><h2 className="font-semibold">Histórico de provisionamento</h2><p className="text-xs text-muted-foreground">{selectedInstanceId ? "Eventos da instância selecionada" : "Selecione uma instância para consultar os eventos"}</p></div>
          {!selectedInstanceId ? <p className="p-6 text-sm text-muted-foreground">Nenhuma instância selecionada.</p> : selectedEvents.length === 0 ? <p className="p-6 text-sm text-muted-foreground">Ainda não há eventos para esta instância.</p> : <div className="divide-y">{selectedEvents.map((event) => <div key={event.id} className="flex flex-col gap-1 p-4 sm:flex-row sm:items-center sm:justify-between"><div><p className="text-sm font-medium">{event.tipo.replaceAll("_", " ")}</p><p className="text-xs text-muted-foreground">{event.mensagem_segura || "Sem detalhes"}</p><p className="text-xs text-muted-foreground">Responsável: {event.ator_nome || "Não identificado"}</p></div><div className="text-xs text-muted-foreground">{event.status === "concluido" ? "Concluído" : event.status} · {new Date(event.iniciado_em).toLocaleString("pt-BR")}</div></div>)}</div>}
        </section>
        <p className="mt-4 text-xs text-muted-foreground">Esta etapa registra e acompanha instâncias. A criação automática de projetos, health checks reais e integração com cofres de segredos serão etapas separadas.</p>
      </main>
    </div>
  );
}
