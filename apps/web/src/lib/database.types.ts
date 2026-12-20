
export type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[]

export type Database = {
  
  "graphql_public": {
          Tables: {
            [_ in never]: never
          }
          Views: {
            [_ in never]: never
          }
          Functions: {
            "graphql":
{ Args: { "extensions"?: Json,"operationName"?: string,"query"?: string,"variables"?: Json }; Returns: Json
                           }
          }
          Enums: {
            [_ in never]: never
          }
          CompositeTypes: {
            [_ in never]: never
          }
        },"public": {
          Tables: {
            "app_configs": {
                  Row: {
                    "android_package": string | null,"android_signing_status": string,"app_name": string,"build_number": number,"category": string | null,"description": string | null,"ios_bundle_id": string | null,"ios_signing_status": string,"keywords": string | null,"privacy_policy_url": string | null,"project_id": string,"promotional_text": string | null,"release_notes": string | null,"short_description": string | null,"subtitle": string | null,"support_url": string | null,"updated_at": string,"version_name": string
                  }
                  ComputedFields: never
                  Insert: {
                    "android_package"?: string | null,"android_signing_status"?: string,"app_name"?: string,"build_number"?: number,"category"?: string | null,"description"?: string | null,"ios_bundle_id"?: string | null,"ios_signing_status"?: string,"keywords"?: string | null,"privacy_policy_url"?: string | null,"project_id": string,"promotional_text"?: string | null,"release_notes"?: string | null,"short_description"?: string | null,"subtitle"?: string | null,"support_url"?: string | null,"updated_at"?: string,"version_name"?: string
                  }
                  Update: {
                    "android_package"?: string | null,"android_signing_status"?: string,"app_name"?: string,"build_number"?: number,"category"?: string | null,"description"?: string | null,"ios_bundle_id"?: string | null,"ios_signing_status"?: string,"keywords"?: string | null,"privacy_policy_url"?: string | null,"project_id"?: string,"promotional_text"?: string | null,"release_notes"?: string | null,"short_description"?: string | null,"subtitle"?: string | null,"support_url"?: string | null,"updated_at"?: string,"version_name"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "app_configs_project_id_fkey"
      columns: ["project_id"]
isOneToOne: true
      referencedRelation: "projects"
      referencedColumns: ["id"]
    }
                  ]
                },"audit_logs": {
                  Row: {
                    "action": string,"actor_id": string | null,"created_at": string,"id": number,"metadata": NonNullable<Json>,"target_id": string | null,"target_type": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "action": string,"actor_id"?: string | null,"created_at"?: string,"id"?: never,"metadata"?: NonNullable<Json>,"target_id"?: string | null,"target_type"?: string | null
                  }
                  Update: {
                    "action"?: string,"actor_id"?: string | null,"created_at"?: string,"id"?: never,"metadata"?: NonNullable<Json>,"target_id"?: string | null,"target_type"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "audit_logs_actor_id_fkey"
      columns: ["actor_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                },"credit_accounts": {
                  Row: {
                    "balance": number,"lifetime_spent": number,"updated_at": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "balance"?: number,"lifetime_spent"?: number,"updated_at"?: string,"user_id": string
                  }
                  Update: {
                    "balance"?: number,"lifetime_spent"?: number,"updated_at"?: string,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "credit_accounts_user_id_fkey"
      columns: ["user_id"]
isOneToOne: true
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                },"credit_transactions": {
                  Row: {
                    "amount": number,"balance_after": number,"created_at": string,"id": string,"metadata": NonNullable<Json>,"reason": Database["public"]['Enums']["credit_reason"],"reference": string | null,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "amount": number,"balance_after": number,"created_at"?: string,"id"?: string,"metadata"?: NonNullable<Json>,"reason": Database["public"]['Enums']["credit_reason"],"reference"?: string | null,"user_id": string
                  }
                  Update: {
                    "amount"?: number,"balance_after"?: number,"created_at"?: string,"id"?: string,"metadata"?: NonNullable<Json>,"reason"?: Database["public"]['Enums']["credit_reason"],"reference"?: string | null,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "credit_transactions_user_id_fkey"
      columns: ["user_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                },"mobile_builds": {
                  Row: {
                    "artifact_url": string | null,"build_number": number,"created_at": string,"error": string | null,"external_build_id": string | null,"finished_at": string | null,"id": string,"logs_url": string | null,"platform": Database["public"]['Enums']["build_platform"],"project_id": string,"provider": string,"started_at": string | null,"status": Database["public"]['Enums']["build_status"],"version_name": string
                  }
                  ComputedFields: never
                  Insert: {
                    "artifact_url"?: string | null,"build_number": number,"created_at"?: string,"error"?: string | null,"external_build_id"?: string | null,"finished_at"?: string | null,"id"?: string,"logs_url"?: string | null,"platform": Database["public"]['Enums']["build_platform"],"project_id": string,"provider"?: string,"started_at"?: string | null,"status"?: Database["public"]['Enums']["build_status"],"version_name": string
                  }
                  Update: {
                    "artifact_url"?: string | null,"build_number"?: number,"created_at"?: string,"error"?: string | null,"external_build_id"?: string | null,"finished_at"?: string | null,"id"?: string,"logs_url"?: string | null,"platform"?: Database["public"]['Enums']["build_platform"],"project_id"?: string,"provider"?: string,"started_at"?: string | null,"status"?: Database["public"]['Enums']["build_status"],"version_name"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "mobile_builds_project_id_fkey"
      columns: ["project_id"]
isOneToOne: false
      referencedRelation: "projects"
      referencedColumns: ["id"]
    }
                  ]
                },"pipeline_runs": {
                  Row: {
                    "attempt": number,"created_at": string,"error": string | null,"evidence": NonNullable<Json>,"finished_at": string | null,"id": string,"project_id": string,"stage": Database["public"]['Enums']["pipeline_stage"],"started_at": string | null,"status": Database["public"]['Enums']["run_status"],"summary": string
                  }
                  ComputedFields: never
                  Insert: {
                    "attempt"?: number,"created_at"?: string,"error"?: string | null,"evidence"?: NonNullable<Json>,"finished_at"?: string | null,"id"?: string,"project_id": string,"stage": Database["public"]['Enums']["pipeline_stage"],"started_at"?: string | null,"status"?: Database["public"]['Enums']["run_status"],"summary"?: string
                  }
                  Update: {
                    "attempt"?: number,"created_at"?: string,"error"?: string | null,"evidence"?: NonNullable<Json>,"finished_at"?: string | null,"id"?: string,"project_id"?: string,"stage"?: Database["public"]['Enums']["pipeline_stage"],"started_at"?: string | null,"status"?: Database["public"]['Enums']["run_status"],"summary"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "pipeline_runs_project_id_fkey"
      columns: ["project_id"]
isOneToOne: false
      referencedRelation: "projects"
      referencedColumns: ["id"]
    }
                  ]
                },"plans": {
                  Row: {
                    "created_at": string,"description": string,"features": NonNullable<Json>,"id": string,"is_active": boolean,"max_active_projects": number,"monthly_credits": number,"name": string,"price_monthly_cents": number,"sort_order": number,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"description"?: string,"features"?: NonNullable<Json>,"id": string,"is_active"?: boolean,"max_active_projects": number,"monthly_credits": number,"name": string,"price_monthly_cents"?: number,"sort_order"?: number,"updated_at"?: string
                  }
                  Update: {
                    "created_at"?: string,"description"?: string,"features"?: NonNullable<Json>,"id"?: string,"is_active"?: boolean,"max_active_projects"?: number,"monthly_credits"?: number,"name"?: string,"price_monthly_cents"?: number,"sort_order"?: number,"updated_at"?: string
                  }
                  Relationships: [
                    
                  ]
                },"profiles": {
                  Row: {
                    "avatar_url": string | null,"created_at": string,"email": string,"full_name": string | null,"id": string,"onboarded_at": string | null,"role": Database["public"]['Enums']["user_role"],"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "avatar_url"?: string | null,"created_at"?: string,"email": string,"full_name"?: string | null,"id": string,"onboarded_at"?: string | null,"role"?: Database["public"]['Enums']["user_role"],"updated_at"?: string
                  }
                  Update: {
                    "avatar_url"?: string | null,"created_at"?: string,"email"?: string,"full_name"?: string | null,"id"?: string,"onboarded_at"?: string | null,"role"?: Database["public"]['Enums']["user_role"],"updated_at"?: string
                  }
                  Relationships: [
                    
                  ]
                },"project_files": {
                  Row: {
                    "content": string,"id": string,"path": string,"project_id": string,"size_bytes": number | null,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "content"?: string,"id"?: string,"path": string,"project_id": string,"size_bytes"?: never,"updated_at"?: string
                  }
                  Update: {
                    "content"?: string,"id"?: string,"path"?: string,"project_id"?: string,"size_bytes"?: never,"updated_at"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "project_files_project_id_fkey"
      columns: ["project_id"]
isOneToOne: false
      referencedRelation: "projects"
      referencedColumns: ["id"]
    }
                  ]
                },"project_messages": {
                  Row: {
                    "content": string,"created_at": string,"id": string,"metadata": NonNullable<Json>,"project_id": string,"role": Database["public"]['Enums']["message_role"],"stage": Database["public"]['Enums']["pipeline_stage"] | null
                  }
                  ComputedFields: never
                  Insert: {
                    "content": string,"created_at"?: string,"id"?: string,"metadata"?: NonNullable<Json>,"project_id": string,"role": Database["public"]['Enums']["message_role"],"stage"?: Database["public"]['Enums']["pipeline_stage"] | null
                  }
                  Update: {
                    "content"?: string,"created_at"?: string,"id"?: string,"metadata"?: NonNullable<Json>,"project_id"?: string,"role"?: Database["public"]['Enums']["message_role"],"stage"?: Database["public"]['Enums']["pipeline_stage"] | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "project_messages_project_id_fkey"
      columns: ["project_id"]
isOneToOne: false
      referencedRelation: "projects"
      referencedColumns: ["id"]
    }
                  ]
                },"project_plans": {
                  Row: {
                    "approved_at": string | null,"created_at": string,"id": string,"project_id": string,"questions": NonNullable<Json>,"spec": NonNullable<Json>,"summary": string,"version": number
                  }
                  ComputedFields: never
                  Insert: {
                    "approved_at"?: string | null,"created_at"?: string,"id"?: string,"project_id": string,"questions"?: NonNullable<Json>,"spec"?: NonNullable<Json>,"summary"?: string,"version": number
                  }
                  Update: {
                    "approved_at"?: string | null,"created_at"?: string,"id"?: string,"project_id"?: string,"questions"?: NonNullable<Json>,"spec"?: NonNullable<Json>,"summary"?: string,"version"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "project_plans_project_id_fkey"
      columns: ["project_id"]
isOneToOne: false
      referencedRelation: "projects"
      referencedColumns: ["id"]
    }
                  ]
                },"project_versions": {
                  Row: {
                    "created_at": string,"created_by": string | null,"files": NonNullable<Json>,"id": string,"message": string,"project_id": string,"version": number
                  }
                  ComputedFields: never
                  Insert: {
                    "created_at"?: string,"created_by"?: string | null,"files"?: NonNullable<Json>,"id"?: string,"message"?: string,"project_id": string,"version": number
                  }
                  Update: {
                    "created_at"?: string,"created_by"?: string | null,"files"?: NonNullable<Json>,"id"?: string,"message"?: string,"project_id"?: string,"version"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "project_versions_created_by_fkey"
      columns: ["created_by"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "project_versions_project_id_fkey"
      columns: ["project_id"]
isOneToOne: false
      referencedRelation: "projects"
      referencedColumns: ["id"]
    }
                  ]
                },"projects": {
                  Row: {
                    "archived_at": string | null,"created_at": string,"current_version": number,"description": string,"id": string,"name": string,"owner_id": string,"platform": Database["public"]['Enums']["project_platform"],"prompt": string,"stage": Database["public"]['Enums']["pipeline_stage"],"status": Database["public"]['Enums']["project_status"],"template_id": string | null,"thumbnail_path": string | null,"updated_at": string
                  }
                  ComputedFields: never
                  Insert: {
                    "archived_at"?: string | null,"created_at"?: string,"current_version"?: number,"description"?: string,"id"?: string,"name": string,"owner_id": string,"platform"?: Database["public"]['Enums']["project_platform"],"prompt"?: string,"stage"?: Database["public"]['Enums']["pipeline_stage"],"status"?: Database["public"]['Enums']["project_status"],"template_id"?: string | null,"thumbnail_path"?: string | null,"updated_at"?: string
                  }
                  Update: {
                    "archived_at"?: string | null,"created_at"?: string,"current_version"?: number,"description"?: string,"id"?: string,"name"?: string,"owner_id"?: string,"platform"?: Database["public"]['Enums']["project_platform"],"prompt"?: string,"stage"?: Database["public"]['Enums']["pipeline_stage"],"status"?: Database["public"]['Enums']["project_status"],"template_id"?: string | null,"thumbnail_path"?: string | null,"updated_at"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "projects_owner_id_fkey"
      columns: ["owner_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                },"store_assets": {
                  Row: {
                    "content_type": string,"created_at": string,"height": number,"id": string,"kind": Database["public"]['Enums']["asset_kind"],"project_id": string,"storage_path": string,"width": number
                  }
                  ComputedFields: never
                  Insert: {
                    "content_type": string,"created_at"?: string,"height": number,"id"?: string,"kind": Database["public"]['Enums']["asset_kind"],"project_id": string,"storage_path": string,"width": number
                  }
                  Update: {
                    "content_type"?: string,"created_at"?: string,"height"?: number,"id"?: string,"kind"?: Database["public"]['Enums']["asset_kind"],"project_id"?: string,"storage_path"?: string,"width"?: number
                  }
                  Relationships: [
                    {
      foreignKeyName: "store_assets_project_id_fkey"
      columns: ["project_id"]
isOneToOne: false
      referencedRelation: "projects"
      referencedColumns: ["id"]
    }
                  ]
                },"store_connections": {
                  Row: {
                    "account_id": string | null,"account_label": string | null,"created_at": string,"credential_secret_id": string | null,"id": string,"last_error": string | null,"owner_id": string,"provider": Database["public"]['Enums']["store_provider"],"status": Database["public"]['Enums']["connection_status"],"updated_at": string,"verified_at": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "account_id"?: string | null,"account_label"?: string | null,"created_at"?: string,"credential_secret_id"?: string | null,"id"?: string,"last_error"?: string | null,"owner_id": string,"provider": Database["public"]['Enums']["store_provider"],"status"?: Database["public"]['Enums']["connection_status"],"updated_at"?: string,"verified_at"?: string | null
                  }
                  Update: {
                    "account_id"?: string | null,"account_label"?: string | null,"created_at"?: string,"credential_secret_id"?: string | null,"id"?: string,"last_error"?: string | null,"owner_id"?: string,"provider"?: Database["public"]['Enums']["store_provider"],"status"?: Database["public"]['Enums']["connection_status"],"updated_at"?: string,"verified_at"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "store_connections_owner_id_fkey"
      columns: ["owner_id"]
isOneToOne: false
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                },"store_submissions": {
                  Row: {
                    "build_id": string,"created_at": string,"error": string | null,"external_submission_id": string | null,"id": string,"last_status_raw": Json | null,"project_id": string,"status": Database["public"]['Enums']["submission_status"],"status_checked_at": string | null,"store": Database["public"]['Enums']["store_provider"],"store_url": string | null,"track": string,"updated_at": string,"verified_at": string | null
                  }
                  ComputedFields: never
                  Insert: {
                    "build_id": string,"created_at"?: string,"error"?: string | null,"external_submission_id"?: string | null,"id"?: string,"last_status_raw"?: Json | null,"project_id": string,"status"?: Database["public"]['Enums']["submission_status"],"status_checked_at"?: string | null,"store": Database["public"]['Enums']["store_provider"],"store_url"?: string | null,"track": string,"updated_at"?: string,"verified_at"?: string | null
                  }
                  Update: {
                    "build_id"?: string,"created_at"?: string,"error"?: string | null,"external_submission_id"?: string | null,"id"?: string,"last_status_raw"?: Json | null,"project_id"?: string,"status"?: Database["public"]['Enums']["submission_status"],"status_checked_at"?: string | null,"store"?: Database["public"]['Enums']["store_provider"],"store_url"?: string | null,"track"?: string,"updated_at"?: string,"verified_at"?: string | null
                  }
                  Relationships: [
                    {
      foreignKeyName: "store_submissions_build_id_fkey"
      columns: ["build_id"]
isOneToOne: false
      referencedRelation: "mobile_builds"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "store_submissions_project_id_fkey"
      columns: ["project_id"]
isOneToOne: false
      referencedRelation: "projects"
      referencedColumns: ["id"]
    }
                  ]
                },"subscriptions": {
                  Row: {
                    "cancel_at_period_end": boolean,"created_at": string,"current_period_end": string | null,"current_period_start": string,"plan_id": string,"provider": string | null,"provider_customer_id": string | null,"provider_subscription_id": string | null,"status": Database["public"]['Enums']["subscription_status"],"updated_at": string,"user_id": string
                  }
                  ComputedFields: never
                  Insert: {
                    "cancel_at_period_end"?: boolean,"created_at"?: string,"current_period_end"?: string | null,"current_period_start"?: string,"plan_id": string,"provider"?: string | null,"provider_customer_id"?: string | null,"provider_subscription_id"?: string | null,"status"?: Database["public"]['Enums']["subscription_status"],"updated_at"?: string,"user_id": string
                  }
                  Update: {
                    "cancel_at_period_end"?: boolean,"created_at"?: string,"current_period_end"?: string | null,"current_period_start"?: string,"plan_id"?: string,"provider"?: string | null,"provider_customer_id"?: string | null,"provider_subscription_id"?: string | null,"status"?: Database["public"]['Enums']["subscription_status"],"updated_at"?: string,"user_id"?: string
                  }
                  Relationships: [
                    {
      foreignKeyName: "subscriptions_plan_id_fkey"
      columns: ["plan_id"]
isOneToOne: false
      referencedRelation: "plans"
      referencedColumns: ["id"]
    },{
      foreignKeyName: "subscriptions_user_id_fkey"
      columns: ["user_id"]
isOneToOne: true
      referencedRelation: "profiles"
      referencedColumns: ["id"]
    }
                  ]
                }
          }
          Views: {
            [_ in never]: never
          }
          Functions: {
            "apply_credit_change":
{ Args: { "p_amount": number,"p_metadata"?: Json,"p_reason": Database["public"]['Enums']["credit_reason"],"p_reference"?: string,"p_user_id": string }; Returns: number
                           },
"approve_project_plan":
{ Args: { "p_plan_id": string }; Returns: string
                           },
"get_dashboard_stats":
{ Args: Record<PropertyKey, never>; Returns: Json
                           },
"is_admin":
{ Args: Record<PropertyKey, never>; Returns: boolean
                           },
"owns_project":
{ Args: { "p_project_id": string }; Returns: boolean
                           }
          }
          Enums: {
            "asset_kind": "icon"|"phone_screenshot"|"tablet_screenshot"|"feature_graphic","build_platform": "ios"|"android","build_status": "queued"|"in_progress"|"finished"|"errored"|"canceled","connection_status": "pending_verification"|"verified"|"invalid"|"revoked","credit_reason": "signup_bonus"|"monthly_grant"|"purchase"|"ai_generation"|"ai_chat"|"build"|"refund"|"admin_adjustment","message_role": "user"|"assistant"|"system","pipeline_stage": "idea"|"plan"|"build"|"preview"|"repair"|"test"|"package"|"publish","project_platform": "web"|"mobile"|"universal","project_status": "draft"|"generating"|"building"|"ready"|"error"|"archived","run_status": "queued"|"running"|"waiting_for_user"|"succeeded"|"failed"|"canceled","store_provider": "apple"|"google","submission_status": "preparing"|"submitted"|"in_review"|"approved"|"rejected"|"live"|"failed","subscription_status": "active"|"trialing"|"past_due"|"canceled"|"incomplete","user_role": "user"|"admin"
          }
          CompositeTypes: {
            [_ in never]: never
          }
        }
}

type DatabaseWithoutInternals = Omit<Database, '__InternalSupabase'>

type DefaultSchema = DatabaseWithoutInternals[Extract<keyof Database, "public">]

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
        DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])
    : never = never
> = DefaultSchemaTableNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? (DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"] &
      DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Views"])[TableName] extends {
      Row: infer R
    }
    ? R
    : never
  : DefaultSchemaTableNameOrOptions extends keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
  ? (DefaultSchema["Tables"] & DefaultSchema["Views"])[DefaultSchemaTableNameOrOptions] extends {
      Row: infer R
    }
    ? R
    : never
  : never

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never
> = DefaultSchemaTableNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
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
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]]["Tables"]
    : never = never
> = DefaultSchemaTableNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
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
  EnumName extends DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"]
    : never = never
> = DefaultSchemaEnumNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][EnumName]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
  ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
  : never

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals
  }
    ? keyof DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"]
    : never = never
> = PublicCompositeTypeNameOrOptions extends { schema: keyof DatabaseWithoutInternals }
  ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]]["CompositeTypes"][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends keyof DefaultSchema["CompositeTypes"]
  ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
  : never

export const Constants = {
  "graphql_public": {
          Enums: {
            
          }
        },"public": {
          Enums: {
            "asset_kind": ["icon", "phone_screenshot", "tablet_screenshot", "feature_graphic"],"build_platform": ["ios", "android"],"build_status": ["queued", "in_progress", "finished", "errored", "canceled"],"connection_status": ["pending_verification", "verified", "invalid", "revoked"],"credit_reason": ["signup_bonus", "monthly_grant", "purchase", "ai_generation", "ai_chat", "build", "refund", "admin_adjustment"],"message_role": ["user", "assistant", "system"],"pipeline_stage": ["idea", "plan", "build", "preview", "repair", "test", "package", "publish"],"project_platform": ["web", "mobile", "universal"],"project_status": ["draft", "generating", "building", "ready", "error", "archived"],"run_status": ["queued", "running", "waiting_for_user", "succeeded", "failed", "canceled"],"store_provider": ["apple", "google"],"submission_status": ["preparing", "submitted", "in_review", "approved", "rejected", "live", "failed"],"subscription_status": ["active", "trialing", "past_due", "canceled", "incomplete"],"user_role": ["user", "admin"]
          }
        }
} as const
