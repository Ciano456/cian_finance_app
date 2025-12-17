# ============================================
# Student Name: Cian O'Connor
# Student Email: x22109668@student.ncirl.ie
# Student Number: 22109668
# ============================================

class Invoice < ApplicationRecord
  belongs_to :customer, optional: true

  validates :invoice_number, presence: true, uniqueness: true
  validates :customer_name, presence: true, unless: -> { customer_id.present? }
  validates :c_invoice_close_date, presence: true

  validates :item_total, :adjustment_total, :amount_due,
            numericality: { greater_than_or_equal_to: 0 }

  before_validation :sync_customer_name_from_association

  # Keep the legacy string column readable while we move to customer_id
  def customer_name
    self[:customer]
  end

  def customer_name=(value)
    self[:customer] = value
  end

  # Show the new association when present, otherwise lean on the old field
  def display_customer_name
    customer&.name.presence || customer_name.presence
  end

  # Used in views for the picker charts
  def month_name
    c_invoice_close_date&.strftime("%b %Y")
  end

  private

  def sync_customer_name_from_association
    return unless customer_id.present? && customer&.name.present?

    self[:customer] = customer.name
  end
end
