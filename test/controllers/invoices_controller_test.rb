require "test_helper"

class InvoicesControllerTest < ActionDispatch::IntegrationTest
  setup do
    # Minimal invoice record so index/dashboard etc. have something to work with
    @invoice = Invoice.create!(
      invoice_number:       "INV-200",
      customer:             "Test Customer",
      c_invoice_close_date: Date.today,
      item_total:           100,
      adjustment_total:     0,
      amount_due:           100,
      contract_number:      "CN-200"
    )
  end

  test "redirects to login when accessing invoices index without login" do
    get invoices_path
    assert_redirected_to login_path
  end

  test "redirects to login when accessing dashboard without login" do
    get dashboard_invoices_path
    assert_redirected_to login_path
  end

  test "redirects to login when accessing picker without login" do
    get picker_path
    assert_redirected_to login_path
  end

  test "redirects to login when accessing reports without login" do
    get reports_path
    assert_redirected_to login_path
  end
end
