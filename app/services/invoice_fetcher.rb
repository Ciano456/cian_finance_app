class InvoiceFetcher
  # Legacy SQL helper used by the picker; mirrors the grouping expected in old spreadsheets
  def self.call(month_num:, customer: nil)
    year = Time.zone.now.year
    params = [ year, month_num ]

    sql = <<~SQL
      SELECT
        i.invoice_number,
        i.customer,
        i.item_total,
        i.adjustment_total,
        i.amount_due,
        c.c_company_group
      FROM invoices i
      JOIN customers c ON i.customer = c.name
      WHERE c.c_company_group <> 'INTERNAL'
        AND i.c_invoice_close_date IS NOT NULL
        AND EXTRACT(YEAR  FROM i.c_invoice_close_date) = $1
        AND EXTRACT(MONTH FROM i.c_invoice_close_date) = $2
    SQL

    if customer.present?
      sql << " AND i.customer ILIKE $3"
      params << "%#{customer}%"
    end

    sql << " ORDER BY c.c_company_group, i.customer, i.invoice_number"

    rows = ActiveRecord::Base.connection.exec_query(sql, "SQL", params)
    rows.map do |r|
      {
        invoice_number:    r["invoice_number"].to_s.strip,
        customer:          r["customer"].to_s.strip,
        amount:            r["item_total"].to_f,
        adjustment_amount: r["adjustment_total"].to_f,
        total_amount:      r["amount_due"].to_f,
        company_group:     (r["c_company_group"] || "Unassigned").to_s.strip,
        selected:          false
      }
    end
  end
end
