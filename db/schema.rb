# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_06_23_120000) do
  create_schema "extensions"

  # These are extensions that must be enabled in order to support this database
  enable_extension "extensions.pg_stat_statements"
  enable_extension "extensions.pgcrypto"
  enable_extension "extensions.uuid-ossp"
  enable_extension "pg_catalog.plpgsql"
  enable_extension "vault.supabase_vault"

  create_table "public.accounts", id: :uuid, default: nil, force: :cascade do |t|
    t.string "api_key_hash"
    t.string "api_key_prefix"
    t.timestamptz "created_at", default: -> { "now()" }, null: false
    t.text "email", null: false
    t.index ["api_key_hash"], name: "index_accounts_on_api_key_hash", unique: true
    t.unique_constraint ["email"], name: "accounts_email_key"
  end

  create_table "public.logs", id: :bigint, default: nil, force: :cascade do |t|
    t.text "level"
    t.timestamptz "logged_at", null: false
    t.text "message", null: false
    t.jsonb "metadata", default: {}, null: false
    t.uuid "project_id", null: false
    t.timestamptz "received_at", default: -> { "now()" }, null: false
    t.index ["metadata"], name: "logs_metadata_idx", using: :gin
    t.index ["project_id", "level", "logged_at"], name: "logs_project_id_level_logged_at_idx", order: { logged_at: :desc }
    t.index ["project_id", "logged_at"], name: "logs_project_id_logged_at_idx", order: { logged_at: :desc }
  end

  create_table "public.projects", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.uuid "account_id", null: false
    t.timestamptz "created_at", default: -> { "now()" }, null: false
    t.text "name", null: false
    t.timestamptz "token_created_at", default: -> { "now()" }, null: false
    t.text "token_hash", null: false
    t.timestamptz "token_last_used_at"
    t.text "token_prefix"

    t.unique_constraint ["token_hash"], name: "projects_token_hash_key"
  end

  add_foreign_key "public.accounts", "auth.users", column: "id", name: "accounts_id_fkey", on_delete: :cascade
  add_foreign_key "public.logs", "public.projects", name: "logs_project_id_fkey", on_delete: :cascade
  add_foreign_key "public.projects", "public.accounts", name: "projects_account_id_fkey", on_delete: :cascade

end
