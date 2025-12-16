class Invoice < ApplicationRecord
  belongs_to :customer, optional: true

  validates :invoice_number, presence: true, uniqueness: true
  validates :customer_name, presence: true, unless: -> { customer_id.present? }
  validates :c_invoice_close_date, presence: true

  validates :item_total, :adjustment_total, :amount_due,
            numericality: { greater_than_or_equal_to: 0 }

  before_validation :sync_customer_name_from_association

  # Returns the stored legacy customer string
  def customer_name
    self[:customer]
  end

  def customer_name=(value)
    self[:customer] = value
  end

  # Prefer associated customer name but fall back to legacy string
  def display_customer_name
    customer&.name.presence || customer_name.presence
  end

  # Helper function to get formatted month name from c_invoice_close_date
  def month_name
    c_invoice_close_date&.strftime("%b %Y")
  end

  private

  def sync_customer_name_from_association
    return unless customer_id.present? && customer&.name.present?

    self[:customer] = customer.name
  end
end
