class AddCustomerReferenceToInvoices < ActiveRecord::Migration[8.1]
  # Moving invoices to a real FK while keeping the old customer string for now
  disable_ddl_transaction!

  def up
    add_column :invoices, :customer_id, :bigint
    add_index :invoices, :customer_id, algorithm: :concurrently
    add_foreign_key :invoices, :customers

    say_with_time "Backfilling invoices.customer_id from invoices.customer" do
      execute <<~SQL.squish
        UPDATE invoices
        SET customer_id = customers.id
        FROM customers
        WHERE invoices.customer_id IS NULL
          AND invoices.customer IS NOT NULL
          AND LOWER(customers.name) = LOWER(invoices.customer)
      SQL
    end
  end

  def down
    remove_foreign_key :invoices, :customers
    remove_index :invoices, :customer_id
    remove_column :invoices, :customer_id
  end
end
