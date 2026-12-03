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
      central_frota_auditoria: {
        Row: {
          acao: string
          dados_anteriores: Json | null
          dados_novos: Json | null
          empresa_id: string
          id: string
          ocorrido_em: string
          registro_id: string
          tabela: string
          usuario_email: string | null
          usuario_id: string | null
        }
        ComputedFields: never
        Insert: {
          acao: string
          dados_anteriores?: Json | null
          dados_novos?: Json | null
          empresa_id: string
          id?: string
          ocorrido_em?: string
          registro_id: string
          tabela: string
          usuario_email?: string | null
          usuario_id?: string | null
        }
        Update: {
          acao?: string
          dados_anteriores?: Json | null
          dados_novos?: Json | null
          empresa_id?: string
          id?: string
          ocorrido_em?: string
          registro_id?: string
          tabela?: string
          usuario_email?: string | null
          usuario_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "central_frota_auditoria_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
        ]
      }
      central_maps_files: {
        Row: {
          created_at: string
          display_name: string
          empresa_id: string
          file_extension: string
          file_size: number
          id: string
          is_current: boolean
          map_key: string
          mime_type: string | null
          original_file_name: string
          property_name: string
          storage_path: string
          unit_name: string
          uploaded_by: string
          version: number
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          display_name: string
          empresa_id: string
          file_extension: string
          file_size: number
          id?: string
          is_current?: boolean
          map_key?: string
          mime_type?: string | null
          original_file_name: string
          property_name: string
          storage_path: string
          unit_name: string
          uploaded_by: string
          version?: number
        }
        Update: {
          created_at?: string
          display_name?: string
          empresa_id?: string
          file_extension?: string
          file_size?: number
          id?: string
          is_current?: boolean
          map_key?: string
          mime_type?: string | null
          original_file_name?: string
          property_name?: string
          storage_path?: string
          unit_name?: string
          uploaded_by?: string
          version?: number
        }
        Relationships: [
          {
            foreignKeyName: "central_maps_files_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
        ]
      }
      componentes_frota: {
        Row: {
          created_at: string
          criado_por: string | null
          empresa_id: string
          fabricante: string | null
          id: string
          localizacao_estoque: string | null
          modelo: string | null
          numero_serie: string
          observacoes: string | null
          status: string
          tipo: string
          unidade_id: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          criado_por?: string | null
          empresa_id: string
          fabricante?: string | null
          id?: string
          localizacao_estoque?: string | null
          modelo?: string | null
          numero_serie: string
          observacoes?: string | null
          status?: string
          tipo: string
          unidade_id: string
          updated_at?: string
        }
        Update: {
          created_at?: string
          criado_por?: string | null
          empresa_id?: string
          fabricante?: string | null
          id?: string
          localizacao_estoque?: string | null
          modelo?: string | null
          numero_serie?: string
          observacoes?: string | null
          status?: string
          tipo?: string
          unidade_id?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "componentes_frota_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "componentes_frota_unidade_empresa_fkey"
            columns: ["unidade_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "unidades"
            referencedColumns: ["id", "empresa_id"]
          },
        ]
      }
      ct_dispositivos: {
        Row: {
          ativo: boolean
          created_at: string
          criado_por: string | null
          empresa_id: string
          frota_id: string
          id: string
          nome: string
          token_hash: string
          ultimo_acesso_em: string | null
          unidade_id: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          ativo?: boolean
          created_at?: string
          criado_por?: string | null
          empresa_id: string
          frota_id: string
          id?: string
          nome?: string
          token_hash: string
          ultimo_acesso_em?: string | null
          unidade_id: string
          updated_at?: string
        }
        Update: {
          ativo?: boolean
          created_at?: string
          criado_por?: string | null
          empresa_id?: string
          frota_id?: string
          id?: string
          nome?: string
          token_hash?: string
          ultimo_acesso_em?: string | null
          unidade_id?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "ct_dispositivos_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ct_dispositivos_frota_empresa_fkey"
            columns: ["frota_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "frotas"
            referencedColumns: ["id", "empresa_id"]
          },
          {
            foreignKeyName: "ct_dispositivos_unidade_empresa_fkey"
            columns: ["unidade_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "unidades"
            referencedColumns: ["id", "empresa_id"]
          },
        ]
      }
      ct_motoristas: {
        Row: {
          ativo: boolean
          created_at: string
          empresa_id: string
          id: string
          matricula: string
          nome: string
          ultimo_registro_em: string | null
          unidade_id: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          ativo?: boolean
          created_at?: string
          empresa_id: string
          id?: string
          matricula: string
          nome: string
          ultimo_registro_em?: string | null
          unidade_id: string
          updated_at?: string
        }
        Update: {
          ativo?: boolean
          created_at?: string
          empresa_id?: string
          id?: string
          matricula?: string
          nome?: string
          ultimo_registro_em?: string | null
          unidade_id?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "ct_motoristas_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ct_motoristas_unidade_empresa_fkey"
            columns: ["unidade_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "unidades"
            referencedColumns: ["id", "empresa_id"]
          },
        ]
      }
      ct_viagem_equipamentos: {
        Row: {
          adicionado_em: string
          created_at: string
          empresa_id: string
          frota_item_id: string | null
          id: string
          local_id: number
          nome: string
          origem_cadastro: string
          removido_em: string | null
          viagem_id: string
        }
        ComputedFields: never
        Insert: {
          adicionado_em: string
          created_at?: string
          empresa_id: string
          frota_item_id?: string | null
          id?: string
          local_id: number
          nome: string
          origem_cadastro?: string
          removido_em?: string | null
          viagem_id: string
        }
        Update: {
          adicionado_em?: string
          created_at?: string
          empresa_id?: string
          frota_item_id?: string | null
          id?: string
          local_id?: number
          nome?: string
          origem_cadastro?: string
          removido_em?: string | null
          viagem_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "ct_viagem_equipamentos_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ct_viagem_equipamentos_frota_empresa_fkey"
            columns: ["frota_item_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "frotas"
            referencedColumns: ["id", "empresa_id"]
          },
          {
            foreignKeyName: "ct_viagem_equipamentos_viagem_empresa_fkey"
            columns: ["viagem_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "ct_viagens"
            referencedColumns: ["id", "empresa_id"]
          },
        ]
      }
      ct_viagem_eventos: {
        Row: {
          acao: string
          created_at: string
          empresa_id: string
          equipamento_local_id: number
          id: string
          local_id: number
          ocorrido_em: string
          viagem_id: string
        }
        ComputedFields: never
        Insert: {
          acao: string
          created_at?: string
          empresa_id: string
          equipamento_local_id: number
          id?: string
          local_id: number
          ocorrido_em: string
          viagem_id: string
        }
        Update: {
          acao?: string
          created_at?: string
          empresa_id?: string
          equipamento_local_id?: number
          id?: string
          local_id?: number
          ocorrido_em?: string
          viagem_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "ct_viagem_eventos_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ct_viagem_eventos_viagem_empresa_fkey"
            columns: ["viagem_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "ct_viagens"
            referencedColumns: ["id", "empresa_id"]
          },
        ]
      }
      ct_viagens: {
        Row: {
          created_at: string
          destino: string
          dispositivo_id: string
          empresa_id: string
          ended_at: string | null
          final_note: string | null
          frota_id: string
          id: string
          motorista_matricula: string
          motorista_nome: string
          origem: string
          recebido_em: string
          started_at: string
          status: string
          tipo: string
          trip_uuid: string
          unidade_id: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          destino: string
          dispositivo_id: string
          empresa_id: string
          ended_at?: string | null
          final_note?: string | null
          frota_id: string
          id?: string
          motorista_matricula: string
          motorista_nome: string
          origem: string
          recebido_em?: string
          started_at: string
          status: string
          tipo: string
          trip_uuid: string
          unidade_id: string
          updated_at?: string
        }
        Update: {
          created_at?: string
          destino?: string
          dispositivo_id?: string
          empresa_id?: string
          ended_at?: string | null
          final_note?: string | null
          frota_id?: string
          id?: string
          motorista_matricula?: string
          motorista_nome?: string
          origem?: string
          recebido_em?: string
          started_at?: string
          status?: string
          tipo?: string
          trip_uuid?: string
          unidade_id?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "ct_viagens_dispositivo_empresa_fkey"
            columns: ["dispositivo_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "ct_dispositivos"
            referencedColumns: ["id", "empresa_id"]
          },
          {
            foreignKeyName: "ct_viagens_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ct_viagens_frota_empresa_fkey"
            columns: ["frota_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "frotas"
            referencedColumns: ["id", "empresa_id"]
          },
          {
            foreignKeyName: "ct_viagens_unidade_empresa_fkey"
            columns: ["unidade_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "unidades"
            referencedColumns: ["id", "empresa_id"]
          },
        ]
      }
      dispositivos_acesso: {
        Row: {
          bloqueado: boolean
          bloqueado_em: string | null
          bloqueado_por: string | null
          criado_em: string
          device_id: string
          empresa_id: string
          id: string
          nome_dispositivo: string
          ultimo_acesso_em: string
          ultimo_ip: unknown
          user_agent: string | null
          user_email: string | null
          user_id: string
        }
        ComputedFields: never
        Insert: {
          bloqueado?: boolean
          bloqueado_em?: string | null
          bloqueado_por?: string | null
          criado_em?: string
          device_id: string
          empresa_id: string
          id?: string
          nome_dispositivo?: string
          ultimo_acesso_em?: string
          ultimo_ip?: unknown
          user_agent?: string | null
          user_email?: string | null
          user_id: string
        }
        Update: {
          bloqueado?: boolean
          bloqueado_em?: string | null
          bloqueado_por?: string | null
          criado_em?: string
          device_id?: string
          empresa_id?: string
          id?: string
          nome_dispositivo?: string
          ultimo_acesso_em?: string
          ultimo_ip?: unknown
          user_agent?: string | null
          user_email?: string | null
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "dispositivos_acesso_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "dispositivos_acesso_membro_empresa_fkey"
            columns: ["empresa_id", "user_id"]
            isOneToOne: false
            referencedRelation: "empresa_membros"
            referencedColumns: ["empresa_id", "user_id"]
          },
        ]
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
      estoque_movimentacoes: {
        Row: {
          created_at: string
          empresa_id: string
          id: string
          observacao: string | null
          os_id: string | null
          peca_id: string
          quantidade: number
          saldo_anterior: number
          saldo_posterior: number
          tipo: string
          unidade_id: string
          usuario_email: string | null
          usuario_id: string | null
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          empresa_id: string
          id?: string
          observacao?: string | null
          os_id?: string | null
          peca_id: string
          quantidade: number
          saldo_anterior: number
          saldo_posterior: number
          tipo: string
          unidade_id: string
          usuario_email?: string | null
          usuario_id?: string | null
        }
        Update: {
          created_at?: string
          empresa_id?: string
          id?: string
          observacao?: string | null
          os_id?: string | null
          peca_id?: string
          quantidade?: number
          saldo_anterior?: number
          saldo_posterior?: number
          tipo?: string
          unidade_id?: string
          usuario_email?: string | null
          usuario_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "estoque_movimentacoes_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "estoque_movimentacoes_os_empresa_fkey"
            columns: ["os_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "ordens_servico"
            referencedColumns: ["id", "empresa_id"]
          },
          {
            foreignKeyName: "estoque_movimentacoes_peca_empresa_fkey"
            columns: ["peca_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "pecas_catalogo"
            referencedColumns: ["id", "empresa_id"]
          },
          {
            foreignKeyName: "estoque_movimentacoes_unidade_empresa_fkey"
            columns: ["unidade_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "unidades"
            referencedColumns: ["id", "empresa_id"]
          },
        ]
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
      frotas: {
        Row: {
          created_at: string
          criado_por: string | null
          empresa_id: string
          id: string
          identificacao: string | null
          marca: string | null
          modelo: string | null
          numero: string
          observacoes: string | null
          qr_publico_token: string | null
          status: string
          tipo: string
          unidade_id: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          created_at?: string
          criado_por?: string | null
          empresa_id: string
          id?: string
          identificacao?: string | null
          marca?: string | null
          modelo?: string | null
          numero: string
          observacoes?: string | null
          qr_publico_token?: string | null
          status?: string
          tipo: string
          unidade_id: string
          updated_at?: string
        }
        Update: {
          created_at?: string
          criado_por?: string | null
          empresa_id?: string
          id?: string
          identificacao?: string | null
          marca?: string | null
          modelo?: string | null
          numero?: string
          observacoes?: string | null
          qr_publico_token?: string | null
          status?: string
          tipo?: string
          unidade_id?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "frotas_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "frotas_unidade_empresa_fkey"
            columns: ["unidade_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "unidades"
            referencedColumns: ["id", "empresa_id"]
          },
        ]
      }
      historico_edicoes: {
        Row: {
          acao: string
          created_at: string
          detalhe: string | null
          empresa_id: string
          id: string
          os_id: string
          usuario_email: string | null
          usuario_id: string | null
        }
        ComputedFields: never
        Insert: {
          acao: string
          created_at?: string
          detalhe?: string | null
          empresa_id: string
          id?: string
          os_id: string
          usuario_email?: string | null
          usuario_id?: string | null
        }
        Update: {
          acao?: string
          created_at?: string
          detalhe?: string | null
          empresa_id?: string
          id?: string
          os_id?: string
          usuario_email?: string | null
          usuario_id?: string | null
        }
        Relationships: [
          {
            foreignKeyName: "historico_edicoes_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "historico_edicoes_os_empresa_fkey"
            columns: ["os_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "ordens_servico"
            referencedColumns: ["id", "empresa_id"]
          },
        ]
      }
      instalacoes_frota: {
        Row: {
          componente_id: string
          created_at: string
          empresa_id: string
          frota_id: string
          id: string
          instalado_em: string
          instalado_por: string
          instalado_por_email: string | null
          instalado_por_nome: string | null
          motivo_retirada: string | null
          observacoes: string | null
          retirado_em: string | null
          retirado_por: string | null
          retirado_por_email: string | null
          retirado_por_nome: string | null
          status_apos_retirada: string | null
          unidade_id: string
        }
        ComputedFields: never
        Insert: {
          componente_id: string
          created_at?: string
          empresa_id: string
          frota_id: string
          id?: string
          instalado_em?: string
          instalado_por?: string
          instalado_por_email?: string | null
          instalado_por_nome?: string | null
          motivo_retirada?: string | null
          observacoes?: string | null
          retirado_em?: string | null
          retirado_por?: string | null
          retirado_por_email?: string | null
          retirado_por_nome?: string | null
          status_apos_retirada?: string | null
          unidade_id: string
        }
        Update: {
          componente_id?: string
          created_at?: string
          empresa_id?: string
          frota_id?: string
          id?: string
          instalado_em?: string
          instalado_por?: string
          instalado_por_email?: string | null
          instalado_por_nome?: string | null
          motivo_retirada?: string | null
          observacoes?: string | null
          retirado_em?: string | null
          retirado_por?: string | null
          retirado_por_email?: string | null
          retirado_por_nome?: string | null
          status_apos_retirada?: string | null
          unidade_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "instalacoes_frota_componente_empresa_fkey"
            columns: ["componente_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "componentes_frota"
            referencedColumns: ["id", "empresa_id"]
          },
          {
            foreignKeyName: "instalacoes_frota_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "instalacoes_frota_frota_empresa_fkey"
            columns: ["frota_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "frotas"
            referencedColumns: ["id", "empresa_id"]
          },
          {
            foreignKeyName: "instalacoes_frota_unidade_empresa_fkey"
            columns: ["unidade_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "unidades"
            referencedColumns: ["id", "empresa_id"]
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
      movimentacoes_componentes_frota: {
        Row: {
          componente_id: string
          empresa_id: string
          frota_id: string | null
          id: string
          localizacao_destino: string | null
          localizacao_origem: string | null
          observacoes: string | null
          ocorrido_em: string
          responsavel_email: string | null
          responsavel_id: string
          tipo: string
          unidade_id: string
        }
        ComputedFields: never
        Insert: {
          componente_id: string
          empresa_id: string
          frota_id?: string | null
          id?: string
          localizacao_destino?: string | null
          localizacao_origem?: string | null
          observacoes?: string | null
          ocorrido_em?: string
          responsavel_email?: string | null
          responsavel_id?: string
          tipo: string
          unidade_id: string
        }
        Update: {
          componente_id?: string
          empresa_id?: string
          frota_id?: string | null
          id?: string
          localizacao_destino?: string | null
          localizacao_origem?: string | null
          observacoes?: string | null
          ocorrido_em?: string
          responsavel_email?: string | null
          responsavel_id?: string
          tipo?: string
          unidade_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "movimentacoes_componentes_componente_empresa_fkey"
            columns: ["componente_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "componentes_frota"
            referencedColumns: ["id", "empresa_id"]
          },
          {
            foreignKeyName: "movimentacoes_componentes_frota_empresa_fkey"
            columns: ["frota_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "frotas"
            referencedColumns: ["id", "empresa_id"]
          },
          {
            foreignKeyName: "movimentacoes_componentes_frota_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "movimentacoes_componentes_unidade_empresa_fkey"
            columns: ["unidade_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "unidades"
            referencedColumns: ["id", "empresa_id"]
          },
        ]
      }
      ordens_servico: {
        Row: {
          classe_manutencao: string | null
          concluida_em: string | null
          created_at: string
          criado_por_email: string | null
          data_inicio: string | null
          descricao: string | null
          empresa_id: string
          entrada: string | null
          fechada_em: string | null
          fechada_por_email: string | null
          fechada_por_id: string | null
          frota: string
          id: string
          localizacao: string | null
          notas_fecho: string | null
          numero_os: string | null
          numero_os_referencia: string | null
          os_vinculada_id: string | null
          pecas_utilizadas: string | null
          regularizada_em: string | null
          regularizada_por_email: string | null
          sequencia: number | null
          setor: string | null
          solicitacao_os: boolean
          solicitacao_status: string | null
          solicitada_em: string | null
          status: string
          tecnico_email: string | null
          tecnico_id: string | null
          tecnico_nome: string | null
          unidade_id: string
          updated_at: string
          valor_total: number | null
        }
        ComputedFields: never
        Insert: {
          classe_manutencao?: string | null
          concluida_em?: string | null
          created_at?: string
          criado_por_email?: string | null
          data_inicio?: string | null
          descricao?: string | null
          empresa_id: string
          entrada?: string | null
          fechada_em?: string | null
          fechada_por_email?: string | null
          fechada_por_id?: string | null
          frota: string
          id?: string
          localizacao?: string | null
          notas_fecho?: string | null
          numero_os?: string | null
          numero_os_referencia?: string | null
          os_vinculada_id?: string | null
          pecas_utilizadas?: string | null
          regularizada_em?: string | null
          regularizada_por_email?: string | null
          sequencia?: number | null
          setor?: string | null
          solicitacao_os?: boolean
          solicitacao_status?: string | null
          solicitada_em?: string | null
          status?: string
          tecnico_email?: string | null
          tecnico_id?: string | null
          tecnico_nome?: string | null
          unidade_id: string
          updated_at?: string
          valor_total?: number | null
        }
        Update: {
          classe_manutencao?: string | null
          concluida_em?: string | null
          created_at?: string
          criado_por_email?: string | null
          data_inicio?: string | null
          descricao?: string | null
          empresa_id?: string
          entrada?: string | null
          fechada_em?: string | null
          fechada_por_email?: string | null
          fechada_por_id?: string | null
          frota?: string
          id?: string
          localizacao?: string | null
          notas_fecho?: string | null
          numero_os?: string | null
          numero_os_referencia?: string | null
          os_vinculada_id?: string | null
          pecas_utilizadas?: string | null
          regularizada_em?: string | null
          regularizada_por_email?: string | null
          sequencia?: number | null
          setor?: string | null
          solicitacao_os?: boolean
          solicitacao_status?: string | null
          solicitada_em?: string | null
          status?: string
          tecnico_email?: string | null
          tecnico_id?: string | null
          tecnico_nome?: string | null
          unidade_id?: string
          updated_at?: string
          valor_total?: number | null
        }
        Relationships: [
          {
            foreignKeyName: "ordens_servico_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "ordens_servico_os_vinculada_empresa_fkey"
            columns: ["os_vinculada_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "ordens_servico"
            referencedColumns: ["id", "empresa_id"]
          },
          {
            foreignKeyName: "ordens_servico_unidade_empresa_fkey"
            columns: ["unidade_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "unidades"
            referencedColumns: ["id", "empresa_id"]
          },
        ]
      }
      pecas_catalogo: {
        Row: {
          ativo: boolean
          created_at: string
          criado_por_email: string | null
          empresa_id: string
          estoque_atual: number
          estoque_minimo: number
          id: string
          nome: string
          unidade_id: string
          updated_at: string
        }
        ComputedFields: never
        Insert: {
          ativo?: boolean
          created_at?: string
          criado_por_email?: string | null
          empresa_id: string
          estoque_atual?: number
          estoque_minimo?: number
          id?: string
          nome: string
          unidade_id: string
          updated_at?: string
        }
        Update: {
          ativo?: boolean
          created_at?: string
          criado_por_email?: string | null
          empresa_id?: string
          estoque_atual?: number
          estoque_minimo?: number
          id?: string
          nome?: string
          unidade_id?: string
          updated_at?: string
        }
        Relationships: [
          {
            foreignKeyName: "pecas_catalogo_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "pecas_catalogo_unidade_empresa_fkey"
            columns: ["unidade_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "unidades"
            referencedColumns: ["id", "empresa_id"]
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
      sessoes_dispositivo_ativas: {
        Row: {
          atualizado_em: string
          device_id: string
          empresa_id: string
          user_id: string
        }
        ComputedFields: never
        Insert: {
          atualizado_em?: string
          device_id: string
          empresa_id: string
          user_id: string
        }
        Update: {
          atualizado_em?: string
          device_id?: string
          empresa_id?: string
          user_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "sessoes_dispositivo_ativas_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "sessoes_dispositivo_membro_empresa_fkey"
            columns: ["empresa_id", "user_id"]
            isOneToOne: true
            referencedRelation: "empresa_membros"
            referencedColumns: ["empresa_id", "user_id"]
          },
        ]
      }
      transferencias_componentes_frota: {
        Row: {
          cancelada_em: string | null
          cancelada_por: string | null
          componente_id: string
          empresa_id: string
          enviada_em: string
          enviada_por: string
          id: string
          motivo_recusa: string | null
          observacoes: string | null
          recebida_em: string | null
          recebida_por: string | null
          recusada_em: string | null
          recusada_por: string | null
          status: string
          status_anterior: string
          unidade_destino_id: string
          unidade_origem_id: string
        }
        ComputedFields: never
        Insert: {
          cancelada_em?: string | null
          cancelada_por?: string | null
          componente_id: string
          empresa_id: string
          enviada_em?: string
          enviada_por: string
          id?: string
          motivo_recusa?: string | null
          observacoes?: string | null
          recebida_em?: string | null
          recebida_por?: string | null
          recusada_em?: string | null
          recusada_por?: string | null
          status?: string
          status_anterior: string
          unidade_destino_id: string
          unidade_origem_id: string
        }
        Update: {
          cancelada_em?: string | null
          cancelada_por?: string | null
          componente_id?: string
          empresa_id?: string
          enviada_em?: string
          enviada_por?: string
          id?: string
          motivo_recusa?: string | null
          observacoes?: string | null
          recebida_em?: string | null
          recebida_por?: string | null
          recusada_em?: string | null
          recusada_por?: string | null
          status?: string
          status_anterior?: string
          unidade_destino_id?: string
          unidade_origem_id?: string
        }
        Relationships: [
          {
            foreignKeyName: "transferencias_componente_empresa_fkey"
            columns: ["componente_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "componentes_frota"
            referencedColumns: ["id", "empresa_id"]
          },
          {
            foreignKeyName: "transferencias_componentes_frota_empresa_id_fkey"
            columns: ["empresa_id"]
            isOneToOne: false
            referencedRelation: "empresas"
            referencedColumns: ["id"]
          },
          {
            foreignKeyName: "transferencias_destino_empresa_fkey"
            columns: ["unidade_destino_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "unidades"
            referencedColumns: ["id", "empresa_id"]
          },
          {
            foreignKeyName: "transferencias_origem_empresa_fkey"
            columns: ["unidade_origem_id", "empresa_id"]
            isOneToOne: false
            referencedRelation: "unidades"
            referencedColumns: ["id", "empresa_id"]
          },
        ]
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
