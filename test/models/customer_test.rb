require "test_helper"

class CustomerTest < ActiveSupport::TestCase
  test "can create a customer with core attributes" do
    customer = Customer.new(
      name:             "Kerry Foods",
      c_company_group:  "KERRY_GROUP",
      c_company_email:  "kerry@example.com",
      c_legal_entity:   "Kerry Group PLC",
      c_sage_code:      "KERRY01"
    )

    assert customer.save, "Customer with valid attributes should be saved"
    assert_equal "Kerry Foods", customer.name
    assert_equal "KERRY_GROUP", customer.c_company_group
  end

  test "can have many invoices linked by name" do
    customer = Customer.create!(
      name:            "Test Customer",
      c_company_group: "TEST_GROUP"
    )

    invoice1 = Invoice.create!(
      invoice_number:       "INV-100",
      customer:             customer.name,
      c_invoice_close_date: Date.today,
      item_total:           50,
      adjustment_total:     0,
      amount_due:           50
    )

    invoice2 = Invoice.create!(
      invoice_number:       "INV-101",
      customer:             customer.name,
      c_invoice_close_date: Date.today,
      item_total:           75,
      adjustment_total:     0,
      amount_due:           75
    )

    assert_equal 2, customer.invoices.count
    assert_includes customer.invoices, invoice1
    assert_includes customer.invoices, invoice2
  end
end
