class Invoice < ApplicationRecord
  # Link invoices.customer (string) to customers.name
  belongs_to :customer_record,
             class_name: "Customer",
             primary_key: :name,
             foreign_key: :customer,
             optional: true

  validates :invoice_number, presence: true, uniqueness: true
  validates :customer, presence: true
  validates :c_invoice_close_date, presence: true

  validates :item_total, :adjustment_total, :amount_due,
            numericality: { greater_than_or_equal_to: 0 }

  # Helper function to get formatted month name from c_invoice_close_date
  def month_name
    c_invoice_close_date&.strftime("%b %Y")
  end
end
