export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type SaasDatabase = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<SaasDatabase, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "17.1"
  }
  public: {
    Tables: {
      assinaturas: {
        Row: {
          cancelada_em: string | null
          created_at: string
          empresa_id: string
          id: string
          inicio_em: string
          periodo_atual_fim: string | null
          periodo_atual_inicio: string | null
          plano_id: string
          referencia_pagamento: string | null
          status: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          cancelada_em?: string | null
          created_at?: string
          empresa_id: string
          id?: string
          inicio_em?: string
          periodo_atual_fim?: string | null
          periodo_atual_inicio?: string | null
          plano_id: string
          referencia_pagamento?: string | null
          status?: string
          updated_at?: string
        }
        Update: {
          cancelada_em?: string | null
          created_at?: string
          empresa_id?: string
          id?: string
          inicio_em?: string
          periodo_atual_fim?: string | null
          periodo_atual_inicio?: string | null
          plano_id?: string
          referencia_pagamento?: string | null
          status?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "assinaturas_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "assinaturas_plano_id_fkey"
            columns: ["plano_id"]
            isOneToOne: false
            referencedRelation: "planos"
            referencedColumns: ["id"]
          },
        ]
      }
      auditoria_plataforma: {
        Row: {
          acao: string
          ator_id: string | null
          entidade_id: string | null
          entidade_tipo: string
          id: string
          metadados_minimos: NonNullable<Json>
          ocorrido_em: string
          resultado: string
        }
        ComputedFields: never
        Insert: {
          acao: string
          ator_id?: string | null
          entidade_id?: string | null
          entidade_tipo: string
          id?: string
          metadados_minimos?: NonNullable<Json>
          ocorrido_em?: string
          resultado: string
        }
        Update: {
          acao?: string
          ator_id?: string | null
          entidade_id?: string | null
          entidade_tipo?: string
          id?: string
          metadados_minimos?: NonNullable<Json>
          ocorrido_em?: string
          resultado?: string
        }
        Relationships: []
      }
      empresa_membros: {
        Row: {
          ativo: boolean
          created_at: string
          empresa_id: string
          papel_empresa: string
          updated_at: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          ativo?: boolean
          created_at?: string
          empresa_id: string
          papel_empresa?: string
          updated_at?: string
          user_id: string
        }
        Update: {
          ativo?: boolean
          created_at?: string
          empresa_id?: string
          papel_empresa?: string
          updated_at?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "empresa_membros_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
        ]
      }
      empresas: {
        Row: {
          created_at: string
          documento_fiscal: string | null
          email_administrativo: string
          id: string
          nome_exibicao: string
          nome_legal: string
          slug: string
          status: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          documento_fiscal?: string | null
          email_administrativo: string
          id?: string
          nome_exibicao: string
          nome_legal: string
          slug: string
          status?: string
          updated_at?: string
        }
        Update: {
          created_at?: string
          documento_fiscal?: string | null
          email_administrativo?: string
          id?: string
          nome_exibicao?: string
          nome_legal?: string
          slug?: string
          status?: string
          updated_at?: string
        }
        Relationships: []
      }
      eventos_provisionamento: {
        Row: {
          empresa_id: string
          finalizado_em: string | null
          id: string
          idempotency_key: string
          iniciado_em: string
          instancia_id: string | null
          mensagem_segura: string | null
          status: string
          tentativa: number
          tipo: string
        }
        ComputedFields: never
        Insert: {
          empresa_id: string
          finalizado_em?: string | null
          id?: string
          idempotency_key: string
          iniciado_em?: string
          instancia_id?: string | null
          mensagem_segura?: string | null
          status: string
          tentativa?: number
          tipo: string
        }
        Update: {
          empresa_id?: string
          finalizado_em?: string | null
          id?: string
          idempotency_key?: string
          iniciado_em?: string
          instancia_id?: string | null
          mensagem_segura?: string | null
          status?: string
          tentativa?: number
          tipo?: string
        }
        Relationships: [
          {
            foreignKeyName: "eventos_provisionamento_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "eventos_provisionamento_instancia_id_fkey"
            columns: ["instancia_id"]
            isOneToOne: false
            referencedRelation: "instancias"
            referencedColumns: ["id"]
          },
        ]
      }
      instancias: {
        Row: {
          ambiente: string
          created_at: string
          empresa_id: string
          id: string
          project_ref: string
          project_url: string
          provedor: string
          provisionada_em: string | null
          publishable_key_ref: string | null
          secret_ref: string | null
          status: string
          ultimo_health_check_em: string | null
          updated_at: string
          versao_schema: string | null
        }
        ComputedFields: never
        Insert: {
          ambiente: string
          created_at?: string
          empresa_id: string
          id?: string
          project_ref: string
          project_url: string
          provedor?: string
          provisionada_em?: string | null
          publishable_key_ref?: string | null
          secret_ref?: string | null
          status?: string
          ultimo_health_check_em?: string | null
          updated_at?: string
          versao_schema?: string | null
        }
        Update: {
          ambiente?: string
          created_at?: string
          empresa_id?: string
          id?: string
          project_ref?: string
          project_url?: string
          provedor?: string
          provisionada_em?: string | null
          publishable_key_ref?: string | null
          secret_ref?: string | null
          status?: string
          ultimo_health_check_em?: string | null
          updated_at?: string
          versao_schema?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "instancias_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
        ]
      }
      planos: {
        Row: {
          ativo: boolean
          codigo: string
          created_at: string
          descricao: string | null
          id: string
          limite_unidades: number | null
          limite_usuarios: number | null
          nome: string
          recursos: NonNullable<Json>
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          ativo?: boolean
          codigo: string
          created_at?: string
          descricao?: string | null
          id?: string
          limite_unidades?: number | null
          limite_usuarios?: number | null
          nome: string
          recursos?: NonNullable<Json>
          updated_at?: string
        }
        Update: {
          ativo?: boolean
          codigo?: string
          created_at?: string
          descricao?: string | null
          id?: string
          limite_unidades?: number | null
          limite_usuarios?: number | null
          nome?: string
          recursos?: NonNullable<Json>
          updated_at?: string
        }
        Relationships: []
      }
      platform_admins: {
        Row: {
          created_at: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          user_id: string
        }
        Update: {
          created_at?: string
          user_id?: string
        }
        Relationships: []
      }
      unidades: {
        Row: {
          ativa: boolean
          codigo: string
          created_at: string
          empresa_id: string
          id: string
          nome: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          ativa?: boolean
          codigo: string
          created_at?: string
          empresa_id: string
          id?: string
          nome: string
          updated_at?: string
        }
        Update: {
          ativa?: boolean
          codigo?: string
          created_at?: string
          empresa_id?: string
          id?: string
          nome?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "unidades_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
        ]
      }
      usuarios_unidades: {
        Row: {
          ativo: boolean
          created_at: string
          empresa_id: string
          perfil: string
          unidade_id: string
          updated_at: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          ativo?: boolean
          created_at?: string
          empresa_id: string
          perfil: string
          unidade_id: string
          updated_at?: string
          user_id: string
        }
        Update: {
          ativo?: boolean
          created_at?: string
          empresa_id?: string
          perfil?: string
          unidade_id?: string
          updated_at?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "usuarios_unidades_membro_fkey"
            columns: ["empresa_id", "user_id"]
            isOneToOne: false
            referencedRelation: "empresa_membros"
            referencedColumns: ["empresa_id", "user_id"]
          },
          {
            foreignKeyName: "usuarios_unidades_unidade_empresa_fkey"
            columns: ["unidade_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "unidades"
            referencedColumns: ["id", "empresa_id"]
          },
        ]
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      saas_admin_salvar_assinatura: {
        Args: { p_assinatura_id: string; p_ator_id: string; p_payload: Json }
        Returns: Json
      }
      saas_admin_salvar_empresa: {
        Args: { p_ator_id: string; p_payload: Json }
        Returns: Json
      }
      saas_admin_salvar_plano: {
        Args: { p_ator_id: string; p_payload: Json; p_plano_id: string }
        Returns: Json
      }
      saas_admin_vincular_membro_empresa: {
        Args: {
          p_ator_id: string
          p_empresa_id: string
          p_papel_empresa: string
          p_user_id: string
        }
        Returns: Json
      }
      saas_revisar_provisionamento_atomico: {
        Args: { p_ator_id: string; p_decisao: string; p_event_id: string }
        Returns: Json
      }
      saas_solicitar_provisionamento_atomico: {
        Args: {
          p_ator_id: string
          p_empresa_id: string
          p_idempotency_key: string
        }
        Returns: Json
      }
    }
    Enums: {
      [_ in never]: never
    }
    CompositeTypes: {
      [_ in never]: never
    }
  }
}

type DatabaseWithoutInternals = Omit<SaasDatabase, "__InternalSupabase">

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof SaasDatabase, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] &
        DefaultSchema["Views"])
    ? (DefaultSchema["Tables"] &
        DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
        Row: infer R
      }
      ? R
      : never
    : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Insert: infer I
    }
    ? I
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Insert: infer I
      }
      ? I
      : never
    : never

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends (DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never) = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"][TableName] extends {
      Update: infer U
    }
    ? U
    : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
        Update: infer U
      }
      ? U
      : never
    : never

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends (DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never) = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
    : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends (PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never) = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals
}
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
    : never

export const Constants = {
  public: {
    Enums: {},
  },
} as const
