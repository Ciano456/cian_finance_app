class CreateInvoices < ActiveRecord::Migration[8.1]
  def change
    create_table :invoices do |t|
      t.string  :invoice_number,       null: false
      t.string  :customer,             null: false
      t.decimal :item_total,           precision: 15, scale: 2, default: 0, null: false
      t.decimal :adjustment_total,     precision: 15, scale: 2, default: 0, null: false
      t.decimal :amount_due,           precision: 15, scale: 2, default: 0, null: false
      t.date    :c_invoice_close_date, null: false
      t.string  :contract_number
      t.timestamps
    end

    add_index :invoices, :invoice_number
    add_index :invoices, :customer
    add_index :invoices, :c_invoice_close_date
  end
end
