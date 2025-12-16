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

ActiveRecord::Schema[8.1].define(version: 2025_12_16_100500) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "customers", force: :cascade do |t|
    t.string "c_company_email"
    t.string "c_company_group", null: false
    t.string "c_legal_entity"
    t.string "c_sage_code"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["c_company_group"], name: "index_customers_on_c_company_group"
    t.index ["name"], name: "index_customers_on_name"
  end

  create_table "invoices", force: :cascade do |t|
    t.decimal "adjustment_total", precision: 15, scale: 2, default: "0.0", null: false
    t.decimal "amount_due", precision: 15, scale: 2, default: "0.0", null: false
    t.date "c_invoice_close_date", null: false
    t.string "contract_number"
    t.datetime "created_at", null: false
    t.string "customer", null: false
    t.bigint "customer_id"
    t.string "invoice_number", null: false
    t.decimal "item_total", precision: 15, scale: 2, default: "0.0", null: false
    t.datetime "updated_at", null: false
    t.index ["c_invoice_close_date"], name: "index_invoices_on_c_invoice_close_date"
    t.index ["customer"], name: "index_invoices_on_customer"
    t.index ["customer_id"], name: "index_invoices_on_customer_id"
    t.index ["invoice_number"], name: "index_invoices_on_invoice_number"
  end

  add_foreign_key "invoices", "customers"
end
