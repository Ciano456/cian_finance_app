# ============================================
# Student Name: Cian O'Connor
# Student Email: x22109668@student.ncirl.ie
# Student Number: 22109668
# ============================================

class Customer < ApplicationRecord
  has_many :invoices, dependent: :nullify
  has_many :legacy_invoices, class_name: "Invoice", primary_key: :name, foreign_key: :customer

  validates :name, presence: true
  validates :c_company_group, presence: true
end
