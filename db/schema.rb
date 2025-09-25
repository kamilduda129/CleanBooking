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

ActiveRecord::Schema[8.0].define(version: 2025_08_14_205727) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "accounts", force: :cascade do |t|
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "admin_user_roles", force: :cascade do |t|
    t.bigint "admin_user_id", null: false
    t.bigint "role_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id"], name: "index_admin_user_roles_on_admin_user_id"
    t.index ["role_id"], name: "index_admin_user_roles_on_role_id"
  end

  create_table "admin_users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "name"
    t.string "status"
    t.datetime "last_login_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "agency_id"
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "phone"
    t.string "avatar_url"
    t.string "role"
    t.index ["agency_id"], name: "index_admin_users_on_agency_id"
    t.index ["reset_password_token"], name: "index_admin_users_on_reset_password_token", unique: true
  end

  create_table "agencies", force: :cascade do |t|
    t.string "name"
    t.string "owner_email"
    t.string "subdomain"
    t.string "logo_url"
    t.string "contact_phone"
    t.string "subscription_status"
    t.string "timezone"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "stripe_customer_id"
    t.string "stripe_subscription_id"
    t.bigint "package_id"
    t.index ["package_id"], name: "index_agencies_on_package_id"
  end

  create_table "agency_admins", force: :cascade do |t|
    t.bigint "agency_id", null: false
    t.string "email"
    t.string "name"
    t.string "password_digest"
    t.string "role"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.index ["agency_id"], name: "index_agency_admins_on_agency_id"
    t.index ["email"], name: "index_agency_admins_on_email", unique: true
    t.index ["reset_password_token"], name: "index_agency_admins_on_reset_password_token", unique: true
  end

  create_table "api_keys", force: :cascade do |t|
    t.string "name", null: false
    t.string "key_type", null: false
    t.string "key_prefix", null: false
    t.string "key_value", null: false
    t.bigint "agency_id", null: false
    t.datetime "revoked_at"
    t.datetime "last_used_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["agency_id", "key_type"], name: "index_api_keys_on_agency_id_and_key_type"
    t.index ["agency_id"], name: "index_api_keys_on_agency_id"
    t.index ["key_value"], name: "index_api_keys_on_key_value", unique: true
    t.index ["revoked_at"], name: "index_api_keys_on_revoked_at"
  end

  create_table "bookings", force: :cascade do |t|
    t.bigint "agency_id", null: false
    t.bigint "customer_id", null: false
    t.bigint "service_id", null: false
    t.bigint "cleaner_id", null: false
    t.date "scheduled_date"
    t.string "status"
    t.decimal "total_price"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "checklist"
    t.string "duration"
    t.string "assignment_type"
    t.integer "team_id"
    t.string "discount_code"
    t.decimal "price_adjustment"
    t.decimal "price_final"
    t.text "price_adjustment_comment"
    t.decimal "tip"
    t.string "payment_method"
    t.text "extras"
    t.string "where_address"
    t.string "where_city"
    t.string "where_state"
    t.string "where_zip"
    t.string "where_phone"
    t.string "frequency_of_service"
    t.string "type_of_service"
    t.string "total_sq_ft"
    t.string "total_bedrooms"
    t.string "total_bathrooms"
    t.string "dirt_code"
    t.string "duration_option"
    t.string "scheduled_hour"
    t.string "scheduled_minute"
    t.string "scheduled_period"
    t.string "timezone"
    t.string "load_of_laundry"
    t.boolean "dishes"
    t.index ["agency_id"], name: "index_bookings_on_agency_id"
    t.index ["cleaner_id"], name: "index_bookings_on_cleaner_id"
    t.index ["customer_id"], name: "index_bookings_on_customer_id"
    t.index ["service_id"], name: "index_bookings_on_service_id"
  end

  create_table "cleaners", force: :cascade do |t|
    t.bigint "agency_id", null: false
    t.string "email"
    t.string "phone"
    t.text "bio"
    t.string "avatar_url"
    t.string "status"
    t.string "socials"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "first_name"
    t.string "last_name"
    t.string "address"
    t.string "city"
    t.string "state"
    t.string "zip_code"
    t.decimal "hourly_rate"
    t.text "skills"
    t.text "availability"
    t.index ["agency_id"], name: "index_cleaners_on_agency_id"
    t.index ["email"], name: "index_cleaners_on_email", unique: true
    t.index ["reset_password_token"], name: "index_cleaners_on_reset_password_token", unique: true
  end

  create_table "conversations", force: :cascade do |t|
    t.string "subject"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "customers", force: :cascade do |t|
    t.bigint "agency_id", null: false
    t.string "email"
    t.string "phone"
    t.string "password_digest"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "address"
    t.string "city"
    t.string "state"
    t.string "zip_code"
    t.boolean "active"
    t.text "notes"
    t.string "preferred_contact"
    t.text "preferences"
    t.string "avatar_url"
    t.string "first_name"
    t.string "last_name"
    t.index ["agency_id"], name: "index_customers_on_agency_id"
    t.index ["email"], name: "index_customers_on_email", unique: true
    t.index ["reset_password_token"], name: "index_customers_on_reset_password_token", unique: true
  end

  create_table "discounts", force: :cascade do |t|
    t.bigint "agency_id", null: false
    t.string "code", null: false
    t.string "description"
    t.string "discount_type", default: "percentage", null: false
    t.decimal "discount_value", precision: 10, scale: 2, null: false
    t.decimal "minimum_purchase_amount", precision: 10, scale: 2, default: "0.0"
    t.integer "total_usage_limit"
    t.integer "usage_limit_per_customer", default: 1, null: false
    t.integer "usage_count", default: 0
    t.boolean "first_time_customers_only", default: false
    t.datetime "starts_at"
    t.datetime "expires_at"
    t.string "status", default: "active"
    t.jsonb "applicable_services", default: []
    t.boolean "exclude_sale_services", default: false
    t.boolean "apply_to_all_services", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["agency_id", "code"], name: "index_discounts_on_agency_id_and_code", unique: true
    t.index ["agency_id"], name: "index_discounts_on_agency_id"
    t.index ["expires_at"], name: "index_discounts_on_expires_at"
    t.index ["status"], name: "index_discounts_on_status"
  end

  create_table "gift_card_transactions", force: :cascade do |t|
    t.bigint "gift_card_id", null: false
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.integer "transaction_type", default: 0, null: false
    t.text "notes"
    t.bigint "booking_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["booking_id"], name: "index_gift_card_transactions_on_booking_id"
    t.index ["created_at"], name: "index_gift_card_transactions_on_created_at"
    t.index ["gift_card_id"], name: "index_gift_card_transactions_on_gift_card_id"
    t.index ["transaction_type"], name: "index_gift_card_transactions_on_transaction_type"
  end

  create_table "gift_cards", force: :cascade do |t|
    t.bigint "agency_id", null: false
    t.string "code", null: false
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.decimal "balance", precision: 10, scale: 2, default: "0.0", null: false
    t.string "recipient_name", null: false
    t.string "recipient_email", null: false
    t.text "personal_message"
    t.datetime "expires_at", null: false
    t.integer "status", default: 0, null: false
    t.boolean "email_sent", default: false
    t.datetime "sent_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["agency_id", "code"], name: "index_gift_cards_on_agency_id_and_code", unique: true
    t.index ["agency_id"], name: "index_gift_cards_on_agency_id"
    t.index ["expires_at"], name: "index_gift_cards_on_expires_at"
    t.index ["status"], name: "index_gift_cards_on_status"
  end

  create_table "messages", force: :cascade do |t|
    t.bigint "conversation_id", null: false
    t.string "sender_type"
    t.integer "sender_id"
    t.text "content"
    t.datetime "read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conversation_id"], name: "index_messages_on_conversation_id"
  end

  create_table "packages", force: :cascade do |t|
    t.string "name"
    t.json "feature_matrix"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "price"
    t.string "duration"
    t.string "stripe_product_id"
    t.string "custom_domain"
    t.string "multiple_theme"
    t.string "support"
    t.string "qr_code"
    t.string "facebook_pixel"
    t.string "google_analytics"
    t.boolean "is_featured", default: false
    t.text "description"
    t.string "stripe_price_id"
    t.index ["stripe_price_id"], name: "index_packages_on_stripe_price_id"
  end

  create_table "participants", force: :cascade do |t|
    t.bigint "conversation_id", null: false
    t.string "user_type"
    t.integer "user_id"
    t.string "role"
    t.datetime "last_read_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conversation_id"], name: "index_participants_on_conversation_id"
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "agency_id", null: false
    t.string "stripe_payment_id"
    t.integer "amount"
    t.string "currency"
    t.string "status"
    t.datetime "paid_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["agency_id"], name: "index_payments_on_agency_id"
  end

  create_table "places", force: :cascade do |t|
    t.string "name"
    t.float "longitude"
    t.float "latitude"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "pricing_parameter_values", force: :cascade do |t|
    t.string "name", null: false
    t.text "description", null: false
    t.bigint "pricing_parameter_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["pricing_parameter_id"], name: "index_pricing_parameter_values_on_pricing_parameter_id"
  end

  create_table "pricing_parameters", force: :cascade do |t|
    t.string "name", null: false
    t.text "description", null: false
    t.string "parameter_type", default: "custom", null: false
    t.boolean "active", default: true, null: false
    t.bigint "agency_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "archived_at"
    t.index ["active"], name: "index_pricing_parameters_on_active"
    t.index ["agency_id", "parameter_type"], name: "index_pricing_parameters_on_agency_id_and_parameter_type"
    t.index ["agency_id"], name: "index_pricing_parameters_on_agency_id"
  end

  create_table "purchases", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "agency_name"
    t.string "plan_name"
    t.string "subdomain"
    t.integer "amount"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_purchases_on_user_id"
  end

  create_table "roles", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.jsonb "permissions"
    t.boolean "is_preset"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "service_categories", force: :cascade do |t|
    t.bigint "agency_id", null: false
    t.string "name"
    t.text "description"
    t.integer "display_order"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["agency_id"], name: "index_service_categories_on_agency_id"
  end

  create_table "services", force: :cascade do |t|
    t.string "name"
    t.string "slug"
    t.text "description"
    t.integer "base_duration"
    t.string "pricing_model"
    t.decimal "price"
    t.decimal "price_from"
    t.decimal "price_to"
    t.datetime "archived_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "icon"
    t.string "custom_icon"
    t.boolean "hourly_service"
    t.integer "duration_hours"
    t.integer "duration_minutes"
    t.text "sub_services"
    t.integer "display_order"
    t.boolean "staff_only"
    t.boolean "exclude_frequency_discounts"
    t.boolean "exclude_discount_codes"
    t.string "category"
    t.boolean "active"
    t.text "extras"
    t.string "cleaner_count"
    t.integer "agency_id"
    t.integer "category_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "user_agent"
    t.string "ip_address"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "team_members", force: :cascade do |t|
    t.bigint "team_id", null: false
    t.bigint "cleaner_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cleaner_id"], name: "index_team_members_on_cleaner_id"
    t.index ["team_id", "cleaner_id"], name: "index_team_members_on_team_id_and_cleaner_id", unique: true
    t.index ["team_id"], name: "index_team_members_on_team_id"
  end

  create_table "teams", force: :cascade do |t|
    t.string "name", null: false
    t.bigint "agency_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["agency_id", "name"], name: "index_teams_on_agency_id_and_name", unique: true
    t.index ["agency_id"], name: "index_teams_on_agency_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.boolean "verified", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "account_id", null: false
    t.index ["account_id"], name: "index_users_on_account_id"
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "admin_user_roles", "admin_users"
  add_foreign_key "admin_user_roles", "roles"
  add_foreign_key "admin_users", "agencies"
  add_foreign_key "agencies", "packages"
  add_foreign_key "agency_admins", "agencies"
  add_foreign_key "api_keys", "agencies"
  add_foreign_key "bookings", "agencies"
  add_foreign_key "bookings", "cleaners"
  add_foreign_key "bookings", "customers"
  add_foreign_key "bookings", "services"
  add_foreign_key "cleaners", "agencies"
  add_foreign_key "customers", "agencies"
  add_foreign_key "discounts", "agencies"
  add_foreign_key "gift_card_transactions", "bookings"
  add_foreign_key "gift_card_transactions", "gift_cards"
  add_foreign_key "gift_cards", "agencies"
  add_foreign_key "messages", "conversations"
  add_foreign_key "participants", "conversations"
  add_foreign_key "payments", "agencies"
  add_foreign_key "pricing_parameter_values", "pricing_parameters"
  add_foreign_key "pricing_parameters", "agencies"
  add_foreign_key "purchases", "users"
  add_foreign_key "service_categories", "agencies"
  add_foreign_key "sessions", "users"
  add_foreign_key "team_members", "cleaners"
  add_foreign_key "team_members", "teams"
  add_foreign_key "teams", "agencies"
  add_foreign_key "users", "accounts"
end
