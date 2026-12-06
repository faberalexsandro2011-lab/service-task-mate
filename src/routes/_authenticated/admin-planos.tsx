import { useEffect, useState } from "react";
import { createFileRoute, useNavigate } from "@tanstack/react-router";
import { ArrowLeft, CreditCard, Plus, RefreshCw, ShieldCheck } from "lucide-react";
import { supabase } from "@/integrations/supabase/client";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { toast } from "sonner";

type Plan = { id: string; codigo: string; nome: string; descricao: string | null; limite_usuarios: number | null; limite_unidades: number | null; recursos: Record<string, boolean>; ativo: boolean };
type Company = { id: string; nome_exibicao: string; nome_legal: string };
type Subscription = { id: string; empresa_id: string; plano_id: string; status: string; inicio_em: string; periodo_atual_inicio: string | null; periodo_atual_fim: string | null; cancelada_em: string | null; empresas?: { nome_exibicao: string | null; nome_legal: string } | null; planos?: { nome: string } | null };
const resourceOptions = [{ key: "ordens_servico", label: "Ordens de serviço" }, { key: "frotas", label: "Central Frotas" }, { key: "estoque", label: "Estoque" }, { key: "relatorios", label: "Relatórios" }];
const statuses = [{ value: "trial", label: "Período de teste" }, { value: "ativa", label: "Ativa" }, { value: "atrasada", label: "Atrasada" }, { value: "suspensa", label: "Suspensa" }, { value: "cancelada", label: "Cancelada" }, { value: "encerrada", label: "Encerrada" }];

export const Route = createFileRoute("/_authenticated/admin-planos")({
  head: () => ({ meta: [{ title: "Planos e assinaturas — Central OS" }] }),
  component: PlanosAdmin,
});

function PlanosAdmin() {
  const navigate = useNavigate();
  const [plans, setPlans] = useState<Plan[]>([]);
  const [companies, setCompanies] = useState<Company[]>([]);
  const [subscriptions, setSubscriptions] = useState<Subscription[]>([]);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [planForm, setPlanForm] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [code, setCode] = useState("");
  const [name, setName] = useState("");
  const [description, setDescription] = useState("");
  const [userLimit, setUserLimit] = useState("");
  const [unitLimit, setUnitLimit] = useState("");
  const [resources, setResources] = useState<Record<string, boolean>>({});
  const [subForm, setSubForm] = useState(false);
  const [companyId, setCompanyId] = useState("");
  const [planId, setPlanId] = useState("");
  const [subStatus, setSubStatus] = useState("trial");
  const [periodStart, setPeriodStart] = useState("");
  const [periodEnd, setPeriodEnd] = useState("");
  const [periodDrafts, setPeriodDrafts] = useState<Record<string, { start: string; end: string }>>({});

  async function load() {
    setLoading(true);
    const [p, c, s] = await Promise.all([
      supabase.from("planos").select("*").order("created_at", { ascending: false }),
      supabase.from("empresas").select("id,nome_exibicao,nome_legal").order("nome_exibicao"),
      supabase.from("assinaturas").select("*,empresas(nome_exibicao,nome_legal),planos(nome)").order("created_at", { ascending: false }),
    ]);
    const error = p.error || c.error || s.error;
    if (error) {
      toast.error("Não foi possível carregar planos e assinaturas: " + error.message);
      setPlans([]); setCompanies([]); setSubscriptions([]);
    } else {
      setPlans((p.data ?? []) as Plan[]);
      setCompanies((c.data ?? []) as Company[]);
      setSubscriptions((s.data ?? []) as Subscription[]);
      setCompanyId((current) => current || c.data?.[0]?.id || "");
      setPlanId((current) => current || p.data?.find((x: any) => x.ativo)?.id || "");
    }
    setLoading(false);
  }

  useEffect(() => { void load(); }, []);

  function resetPlanForm() {
    setPlanForm(false); setEditingId(null); setCode(""); setName(""); setDescription("");
    setUserLimit(""); setUnitLimit(""); setResources({});
  }

  function editPlan(plan: Plan) {
    setEditingId(plan.id); setCode(plan.codigo); setName(plan.nome); setDescription(plan.descricao ?? "");
    setUserLimit(plan.limite_usuarios == null ? "" : String(plan.limite_usuarios));
    setUnitLimit(plan.limite_unidades == null ? "" : String(plan.limite_unidades));
    setResources(plan.recursos ?? {}); setPlanForm(true);
  }

  async function savePlan(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault(); setSaving(true);
    const payload = {
      codigo: code.trim().toLowerCase().replace(/[^a-z0-9-]/g, "-"),
      nome: name.trim(), descricao: description.trim() || null,
      limite_usuarios: userLimit === "" ? null : Number(userLimit),
      limite_unidades: unitLimit === "" ? null : Number(unitLimit),
      recursos: resources,
    };
    const result = editingId
      ? await supabase.from("planos").update(payload).eq("id", editingId)
      : await supabase.from("planos").insert(payload);
    setSaving(false);
    if (result.error) { toast.error("Não foi possível salvar o plano: " + result.error.message); return; }
    toast.success(editingId ? "Plano atualizado." : "Plano cadastrado.");
    resetPlanForm(); await load();
  }

  async function togglePlan(plan: Plan) {
    const { error } = await supabase.from("planos").update({ ativo: !plan.ativo }).eq("id", plan.id);
    if (error) { toast.error("Não foi possível alterar o plano: " + error.message); return; }
    toast.success(plan.ativo ? "Plano desativado." : "Plano ativado."); await load();
  }

  async function createSubscription(event: React.FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!companyId || !planId) { toast.error("Selecione uma empresa e um plano."); return; }
    setSaving(true);
    const { error } = await supabase.from("assinaturas").insert({
      empresa_id: companyId, plano_id: planId, status: subStatus,
      periodo_atual_inicio: periodStart ? new Date(periodStart).toISOString() : null,
      periodo_atual_fim: periodEnd ? new Date(periodEnd + "T23:59:59").toISOString() : null,
    });
    setSaving(false);
    if (error) { toast.error("Não foi possível criar a assinatura: " + error.message); return; }
    toast.success("Assinatura criada para a empresa."); setSubForm(false);
    setSubStatus("trial"); setPeriodStart(""); setPeriodEnd(""); await load();
  }

  async function updateSubscription(subscription: Subscription, status: string) {
    const patch: Record<string, string | null> = { status };
    if (status === "cancelada") patch.cancelada_em = new Date().toISOString();
    else if (subscription.status === "cancelada") patch.cancelada_em = null;
    const { error } = await supabase.from("assinaturas").update(patch).eq("id", subscription.id);
    if (error) { toast.error("Não foi possível atualizar a assinatura: " + error.message); return; }
    toast.success("Status da assinatura atualizado."); await load();
  }

  async function saveSubscriptionPeriod(subscription: Subscription) {
    const currentStart = subscription.periodo_atual_inicio ? new Date(subscription.periodo_atual_inicio).toISOString().slice(0, 10) : "";
    const currentEnd = subscription.periodo_atual_fim ? new Date(subscription.periodo_atual_fim).toISOString().slice(0, 10) : "";
    const draft = periodDrafts[subscription.id] ?? { start: currentStart, end: currentEnd };
    if (draft.start && draft.end && draft.end < draft.start) {
      toast.error("A data final não pode ser anterior à data inicial.");
      return;
    }
    const { error } = await supabase.from("assinaturas").update({
      periodo_atual_inicio: draft.start ? new Date(draft.start + "T00:00:00").toISOString() : null,
      periodo_atual_fim: draft.end ? new Date(draft.end + "T23:59:59").toISOString() : null,
    }).eq("id", subscription.id);
    if (error) { toast.error("Não foi possível atualizar o período: " + error.message); return; }
    toast.success("Período da assinatura atualizado.");
    setPeriodDrafts((current) => { const next = { ...current }; delete next[subscription.id]; return next; });
    await load();
  }

  return (
    <div className="min-h-screen bg-muted/30">
      <header className="border-b bg-background"><div className="mx-auto flex max-w-6xl items-center justify-between gap-3 px-5 py-4">
        <div className="flex items-center gap-3"><div className="grid size-10 place-items-center rounded-xl bg-primary text-primary-foreground"><CreditCard className="size-5" /></div><div><p className="font-bold">Central OS</p><p className="text-xs text-muted-foreground">Administração da Plataforma</p></div></div>
        <Button variant="outline" onClick={() => navigate({ to: "/admin-plataforma" })}><ArrowLeft className="mr-2 size-4" />Painel principal</Button>
      </div></header>
      <main className="mx-auto max-w-6xl px-5 py-8">
        <div className="mb-7 flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between">
          <div><p className="flex items-center gap-2 text-sm font-medium text-primary"><ShieldCheck className="size-4" /> Gestão SaaS</p><h1 className="mt-2 text-3xl font-bold tracking-tight">Planos e assinaturas</h1><p className="mt-2 text-sm text-muted-foreground">Configure os recursos e limites de cada plano e vincule assinaturas às empresas.</p></div>
          <div className="flex flex-wrap gap-2"><Button variant="outline" onClick={() => void load()}><RefreshCw className="mr-2 size-4" />Atualizar</Button><Button variant="outline" onClick={() => setSubForm(true)} disabled={!companies.length || !plans.some((p) => p.ativo)}>Nova assinatura</Button><Button onClick={() => { resetPlanForm(); setPlanForm(true); }}><Plus className="mr-2 size-4" />Novo plano</Button></div>
        </div>
        <div className="mb-5 grid gap-3 sm:grid-cols-3">
          <div className="rounded-xl border bg-card p-4"><p className="text-sm text-muted-foreground">Planos cadastrados</p><p className="mt-1 text-2xl font-bold">{plans.length}</p></div>
          <div className="rounded-xl border bg-card p-4"><p className="text-sm text-muted-foreground">Planos ativos</p><p className="mt-1 text-2xl font-bold">{plans.filter((p) => p.ativo).length}</p></div>
          <div className="rounded-xl border bg-card p-4"><p className="text-sm text-muted-foreground">Assinaturas vigentes / teste</p><p className="mt-1 text-2xl font-bold">{subscriptions.filter((s) => ["ativa", "trial"].includes(s.status)).length}</p></div>
        </div>
        {planForm && <section className="mb-6 rounded-2xl border bg-card p-5 shadow-sm">
          <div className="mb-5 flex items-start justify-between"><div><h2 className="text-lg font-semibold">{editingId ? "Editar plano" : "Cadastrar plano"}</h2><p className="mt-1 text-sm text-muted-foreground">Limites em branco significam ilimitado. Os recursos selecionados ficam registrados no plano.</p></div><Button variant="ghost" size="sm" onClick={resetPlanForm}>Cancelar</Button></div>
          <form onSubmit={savePlan} className="grid gap-4 sm:grid-cols-2">
            <div className="grid gap-1.5"><Label>Código único *</Label><Input value={code} onChange={(e) => setCode(e.target.value)} required maxLength={40} placeholder="basico" /></div>
            <div className="grid gap-1.5"><Label>Nome do plano *</Label><Input value={name} onChange={(e) => setName(e.target.value)} required maxLength={100} placeholder="Plano Básico" /></div>
            <div className="grid gap-1.5 sm:col-span-2"><Label>Descrição</Label><Input value={description} onChange={(e) => setDescription(e.target.value)} maxLength={500} /></div>
            <div className="grid gap-1.5"><Label>Limite de usuários</Label><Input type="number" min="0" step="1" value={userLimit} onChange={(e) => setUserLimit(e.target.value)} placeholder="Ilimitado" /></div>
            <div className="grid gap-1.5"><Label>Limite de unidades</Label><Input type="number" min="0" step="1" value={unitLimit} onChange={(e) => setUnitLimit(e.target.value)} placeholder="Ilimitado" /></div>
            <div className="grid gap-2 sm:col-span-2"><Label>Recursos incluídos</Label><div className="grid gap-2 sm:grid-cols-2">{resourceOptions.map((item) => <label key={item.key} className="flex items-center gap-2 text-sm"><input type="checkbox" checked={!!resources[item.key]} onChange={(e) => setResources((current) => ({ ...current, [item.key]: e.target.checked }))} />{item.label}</label>)}</div></div>
            <div className="sm:col-span-2"><Button type="submit" disabled={saving}>{saving ? "Salvando..." : editingId ? "Salvar alterações" : "Cadastrar plano"}</Button></div>
          </form>
        </section>}
        {subForm && <section className="mb-6 rounded-2xl border bg-card p-5 shadow-sm">
          <div className="mb-5 flex items-start justify-between"><div><h2 className="text-lg font-semibold">Nova assinatura</h2><p className="mt-1 text-sm text-muted-foreground">A assinatura será vinculada à empresa selecionada.</p></div><Button variant="ghost" size="sm" onClick={() => setSubForm(false)}>Cancelar</Button></div>
          <form onSubmit={createSubscription} className="grid gap-4 sm:grid-cols-2">
            <div className="grid gap-1.5"><Label>Empresa *</Label><select className="h-10 rounded-md border bg-background px-3 text-sm" value={companyId} onChange={(e) => setCompanyId(e.target.value)} required>{companies.map((c) => <option key={c.id} value={c.id}>{c.nome_exibicao || c.nome_legal}</option>)}</select></div>
            <div className="grid gap-1.5"><Label>Plano *</Label><select className="h-10 rounded-md border bg-background px-3 text-sm" value={planId} onChange={(e) => setPlanId(e.target.value)} required>{plans.filter((p) => p.ativo).map((p) => <option key={p.id} value={p.id}>{p.nome}</option>)}</select></div>
            <div className="grid gap-1.5"><Label>Status inicial</Label><select className="h-10 rounded-md border bg-background px-3 text-sm" value={subStatus} onChange={(e) => setSubStatus(e.target.value)}>{statuses.map((s) => <option key={s.value} value={s.value}>{s.label}</option>)}</select></div>
            <div className="grid gap-1.5"><Label>Início do período</Label><Input type="date" value={periodStart} onChange={(e) => setPeriodStart(e.target.value)} /></div>
            <div className="grid gap-1.5"><Label>Fim do período</Label><Input type="date" value={periodEnd} onChange={(e) => setPeriodEnd(e.target.value)} /></div>
            <div className="flex items-end"><Button type="submit" disabled={saving}>{saving ? "Salvando..." : "Criar assinatura"}</Button></div>
          </form>
        </section>}
        <section className="mb-7 overflow-hidden rounded-2xl border bg-card">
          <div className="border-b p-4"><h2 className="font-semibold">Planos disponíveis</h2></div>
          {loading ? <p className="p-6 text-sm text-muted-foreground">Carregando...</p> : plans.length === 0 ? <p className="p-8 text-center text-sm text-muted-foreground">Nenhum plano cadastrado. Use “Novo plano” para começar.</p> : <div className="divide-y">{plans.map((p) => <div key={p.id} className="grid gap-3 p-4 md:grid-cols-[1fr_1fr_auto] md:items-center"><div><p className="font-semibold">{p.nome}</p><p className="text-xs text-muted-foreground">{p.codigo} · {p.descricao || "Sem descrição"}</p></div><div className="text-sm text-muted-foreground"><p>Usuários: {p.limite_usuarios ?? "Ilimitado"} · Unidades: {p.limite_unidades ?? "Ilimitado"}</p><p className="mt-1">{resourceOptions.filter((r) => p.recursos?.[r.key]).map((r) => r.label).join(", ") || "Nenhum recurso marcado"}</p></div><div className="flex flex-wrap items-center gap-2"><span className={"rounded-full px-2.5 py-1 text-xs font-medium " + (p.ativo ? "bg-emerald-100 text-emerald-800" : "bg-muted text-muted-foreground")}>{p.ativo ? "Ativo" : "Inativo"}</span><Button size="sm" variant="outline" onClick={() => editPlan(p)}>Editar</Button><Button size="sm" variant="outline" onClick={() => void togglePlan(p)}>{p.ativo ? "Desativar" : "Ativar"}</Button></div></div>)}</div>}
        </section>
        <section className="overflow-hidden rounded-2xl border bg-card">
          <div className="border-b p-4"><h2 className="font-semibold">Assinaturas das empresas</h2></div>
          {loading ? <p className="p-6 text-sm text-muted-foreground">Carregando...</p> : subscriptions.length === 0 ? <p className="p-8 text-center text-sm text-muted-foreground">Nenhuma assinatura cadastrada.</p> : <div className="divide-y">{subscriptions.map((s) => {
            const savedStart = s.periodo_atual_inicio ? new Date(s.periodo_atual_inicio).toISOString().slice(0, 10) : "";
            const savedEnd = s.periodo_atual_fim ? new Date(s.periodo_atual_fim).toISOString().slice(0, 10) : "";
            const draft = periodDrafts[s.id] ?? { start: savedStart, end: savedEnd };
            return <div key={s.id} className="grid gap-3 p-4 md:grid-cols-[1fr_1fr_190px] md:items-center">
              <div><p className="font-medium">{s.empresas?.nome_exibicao || s.empresas?.nome_legal || "Empresa"}</p><p className="text-sm text-muted-foreground">{s.planos?.nome || "Plano"}</p></div>
              <div className="text-xs text-muted-foreground"><p>Início: {new Date(s.inicio_em).toLocaleDateString("pt-BR")}</p><p>Período: {s.periodo_atual_inicio ? new Date(s.periodo_atual_inicio).toLocaleDateString("pt-BR") : "—"} até {s.periodo_atual_fim ? new Date(s.periodo_atual_fim).toLocaleDateString("pt-BR") : "—"}</p></div>
              <select aria-label="Status da assinatura" className="h-9 rounded-md border bg-background px-2 text-sm" value={s.status} onChange={(e) => void updateSubscription(s, e.target.value)}>{statuses.map((st) => <option key={st.value} value={st.value}>{st.label}</option>)}</select>
              <div className="grid gap-2 sm:grid-cols-2 md:col-span-3 md:grid-cols-[1fr_1fr_auto] md:items-end">
                <div className="grid gap-1"><Label>Início do período</Label><Input type="date" value={draft.start} onChange={(e) => setPeriodDrafts((current) => ({ ...current, [s.id]: { ...draft, start: e.target.value } }))} /></div>
                <div className="grid gap-1"><Label>Fim do período</Label><Input type="date" value={draft.end} onChange={(e) => setPeriodDrafts((current) => ({ ...current, [s.id]: { ...draft, end: e.target.value } }))} /></div>
                <Button size="sm" variant="outline" onClick={() => void saveSubscriptionPeriod(s)}>Salvar período</Button>
              </div>
            </div>;
          })}</div>}
        </section>
        <p className="mt-4 text-xs text-muted-foreground">O cadastro atual controla limites, recursos e status. Valores, cobrança automática e integração de pagamento ainda não estão configurados neste banco.</p>
      </main>
    </div>
  );
}
