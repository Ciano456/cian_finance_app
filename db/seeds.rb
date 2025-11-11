# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
Customer = Class.new(ActiveRecord::Base) { self.table_name = 'customers' }
Invoice  = Class.new(ActiveRecord::Base) { self.table_name = 'invoices' }

Customer.delete_all
Invoice.delete_all

Customer.create!([
  { name: 'Acme Foods',      c_company_group: 'DC_FOOD_CHEM', c_company_email: 'ap@acme.com',  c_sage_code: 'ACM01', c_legal_entity: 'Acme Ltd' },
  { name: 'Blue Labs',       c_company_group: 'DC_MICRO',     c_company_email: 'acc@blue.ie',  c_sage_code: 'BLU01', c_legal_entity: 'Blue Labs Ltd' },
  { name: 'Internal Client', c_company_group: 'INTERNAL',     c_company_email: 'int@pls.ie',   c_sage_code: 'INT01', c_legal_entity: 'PLS' }
])

today = Date.today
Invoice.create!([
  { invoice_number: 'INV-1001', customer: 'Acme Foods',       item_total: 1200, adjustment_total: 0, amount_due: 1200, c_invoice_close_date: today.beginning_of_month + 10, contract_number: 'CQ-1' },
  { invoice_number: 'INV-1002', customer: 'Blue Labs',        item_total:  750, adjustment_total: 0, amount_due:  750, c_invoice_close_date: today.beginning_of_month + 12, contract_number: 'CQ-2' },
  { invoice_number: 'INV-1003', customer: 'Internal Client',  item_total:   10, adjustment_total: 0, amount_due:   10, c_invoice_close_date: today.beginning_of_month + 2,  contract_number: 'CQ-3' }
])

puts "Seeded: #{Customer.count} customers, #{Invoice.count} invoices"
