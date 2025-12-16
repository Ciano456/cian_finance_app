require "test_helper"

class InvoiceTest < ActiveSupport::TestCase
  test "can create an invoice with associated customer" do
    customer = Customer.create!(name: "Test Customer", c_company_group: "Group A")

    invoice = Invoice.new(
      invoice_number:       "INV-123",
      customer:             customer,
      c_invoice_close_date: Date.today,
      item_total:           100.0,
      adjustment_total:     0.0,
      amount_due:           100.0,
      contract_number:      "CN-001"
    )

    assert invoice.save, "Invoice with valid attributes should be saved"
    assert_equal "INV-123", invoice.invoice_number
    assert_equal "Test Customer", invoice.customer_name
    assert_equal customer.id, invoice.customer_id
  end

  test "can still create with a legacy customer name" do
    invoice = Invoice.new(
      invoice_number:       "INV-456",
      customer_name:        "Another Customer",
      c_invoice_close_date: Date.today
    )

    # If you don't set totals explicitly, they should still be numeric (given your schema defaults)
    invoice.save!
    assert_kind_of BigDecimal, invoice.item_total
    assert_kind_of BigDecimal, invoice.adjustment_total
    assert_kind_of BigDecimal, invoice.amount_due
    assert_equal "Another Customer", invoice.customer_name
    assert_nil invoice.customer_id
  end
end
