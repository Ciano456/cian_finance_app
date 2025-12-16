class Customer < ApplicationRecord
  has_many :invoices, dependent: :nullify
  has_many :legacy_invoices, class_name: "Invoice", primary_key: :name, foreign_key: :customer

  validates :name, presence: true
  validates :c_company_group, presence: true
end
