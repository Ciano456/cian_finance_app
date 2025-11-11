class CreateCustomers < ActiveRecord::Migration[8.1]
  def change
    create_table :customers do |t|
      t.string :name,            null: false
      t.string :c_company_group, null: false
      t.string :c_company_email
      t.string :c_sage_code
      t.string :c_legal_entity
      t.timestamps
    end

    add_index :customers, :name
    add_index :customers, :c_company_group
  end
end
