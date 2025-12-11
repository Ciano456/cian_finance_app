class Customer < ApplicationRecord
  # invoices.customer (string) will store the customer's name
  has_many :invoices, primary_key: :name, foreign_key: :customer

  validates :name, presence: true
  validates :c_company_group, presence: true
end
