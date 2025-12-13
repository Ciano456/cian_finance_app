class InvoiceValidator
  def self.call(invoice_numbers:, month:)
    {
      "processed" => invoice_numbers.count,
      "errors_found" => 0,
      "errors" => [],
      "kpi" => {
        "total_sales" => 0.0,
        "invoices" => invoice_numbers.count,
        "errors" => 0,
        "top_customer" => "-"
      }
    }
  end
end
