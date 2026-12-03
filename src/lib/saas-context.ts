import type { SupabaseClient } from "@supabase/supabase-js";
import type { SaasDatabase } from "@/integrations/supabase/saas-types";

type CompanyRole = "proprietario" | "admin" | "gestor" | "membro";

export type SaasUnitContext = {
  id: string;
  codigo: string;
  nome: string;
  perfil: string | null;
};

export type SaasCompanyContext = {
  id: string;
  nome: string;
  slug: string;
  status: string;
  papel: CompanyRole;
  unidades: SaasUnitContext[];
};

export type SaasTenantContext = {
  userId: string;
  empresas: SaasCompanyContext[];
  empresaAtiva: SaasCompanyContext | null;
  unidadeAtiva: SaasUnitContext | null;
  precisaSelecionarEmpresa: boolean;
  precisaSelecionarUnidade: boolean;
};

export type ResolveSaasTenantOptions = {
  empresaIdPreferida?: string | null;
  unidadeIdPreferida?: string | null;
};

/**
 * Resolves the authenticated user's tenant and unit memberships.
 *
 * This function intentionally receives a SaaS Supabase client instead of
 * importing the operational Central OS client. It must only be called with a
 * client authenticated against the SaaS identity project; the legacy
 * production login is not yet wired to this context.
 *
 * RLS remains the source of truth: the function only assembles rows returned
 * by the database and never grants access based on client-provided IDs.
 */
export async function resolveSaasTenantContext(
  client: SupabaseClient<SaasDatabase>,
  options: ResolveSaasTenantOptions = {},
): Promise<SaasTenantContext> {
  const { data: authData, error: authError } = await client.auth.getUser();
  if (authError || !authData.user) {
    throw new Error("Sua sessão não está autenticada no Central OS SaaS.");
  }

  const userId = authData.user.id;
  const { data: memberships, error: membershipsError } = await client
    .from("empresa_membros")
    .select("empresa_id,papel_empresa")
    .eq("user_id", userId)
    .eq("ativo", true);

  if (membershipsError) {
    throw new Error("Não foi possível carregar as empresas vinculadas à sua conta.");
  }

  const validMemberships = (memberships ?? []).filter((membership) =>
    ["proprietario", "admin", "gestor", "membro"].includes(membership.papel_empresa),
  );

  if (validMemberships.length === 0) {
    return {
      userId,
      empresas: [],
      empresaAtiva: null,
      unidadeAtiva: null,
      precisaSelecionarEmpresa: false,
      precisaSelecionarUnidade: false,
    };
  }

  const companyIds = [...new Set(validMemberships.map((membership) => membership.empresa_id))];

  const [companiesResult, unitsResult, unitLinksResult] = await Promise.all([
    client
      .from("empresas")
      .select("id,nome_exibicao,slug,status")
      .in("id", companyIds),
    client
      .from("unidades")
      .select("id,empresa_id,codigo,nome,ativa")
      .in("empresa_id", companyIds)
      .eq("ativa", true),
    client
      .from("usuarios_unidades")
      .select("empresa_id,unidade_id,perfil")
      .eq("user_id", userId)
      .eq("ativo", true)
      .in("empresa_id", companyIds),
  ]);

  if (companiesResult.error || unitsResult.error || unitLinksResult.error) {
    throw new Error("Não foi possível carregar o contexto operacional da sua empresa.");
  }

  const roleByCompany = new Map(
    validMemberships.map((membership) => [membership.empresa_id, membership.papel_empresa as CompanyRole]),
  );
  const profileByUnit = new Map(
    (unitLinksResult.data ?? []).map((link) => [
      link.empresa_id + ":" + link.unidade_id,
      link.perfil,
    ]),
  );

  const empresas: SaasCompanyContext[] = (companiesResult.data ?? [])
    .filter((company) => roleByCompany.has(company.id))
    .map((company) => {
      const papel = roleByCompany.get(company.id)!;
      const isCompanyManager = ["proprietario", "admin", "gestor"].includes(papel);
      const unidades = (unitsResult.data ?? [])
        .filter((unit) => unit.empresa_id === company.id)
        .filter((unit) => isCompanyManager || profileByUnit.has(company.id + ":" + unit.id))
        .map((unit) => ({
          id: unit.id,
          codigo: unit.codigo,
          nome: unit.nome,
          perfil: profileByUnit.get(company.id + ":" + unit.id) ?? null,
        }));

      return {
        id: company.id,
        nome: company.nome_exibicao,
        slug: company.slug,
        status: company.status,
        papel,
        unidades,
      };
    });

  const empresaAtiva =
    empresas.find((company) => company.id === options.empresaIdPreferida) ??
    (empresas.length === 1 ? empresas[0] : null);

  const unidadeAtiva = empresaAtiva
    ? empresaAtiva.unidades.find((unit) => unit.id === options.unidadeIdPreferida) ??
      (empresaAtiva.unidades.length === 1 ? empresaAtiva.unidades[0] : null)
    : null;

  return {
    userId,
    empresas,
    empresaAtiva,
    unidadeAtiva,
    precisaSelecionarEmpresa: empresas.length > 1 && !empresaAtiva,
    precisaSelecionarUnidade:
      !!empresaAtiva && empresaAtiva.unidades.length > 1 && !unidadeAtiva,
  };
}
