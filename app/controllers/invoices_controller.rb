# ============================================
# Student Name: Cian O'Connor
# Student Email: x22109668@student.ncirl.ie
# Student Number: 22109668
# ============================================

require "csv"

class InvoicesController < ApplicationController
  before_action :require_login!
  before_action :set_invoice, only: %i[show edit update destroy]
  before_action :load_customers, only: %i[new create edit update]

  MONTHS_SHORT = {
    1 => "Jan", 2 => "Feb", 3 => "Mar", 4 => "Apr", 5 => "May", 6 => "Jun",
    7 => "Jul", 8 => "Aug", 9 => "Sep", 10 => "Oct", 11 => "Nov", 12 => "Dec"
  }.freeze

  def index
    @invoices = Invoice.includes(:customer).order(c_invoice_close_date: :desc)
  end

  def show
  end

  def new
    @invoice = Invoice.new
  end

  def create
    @invoice = Invoice.new(invoice_params)
    if @invoice.save
      redirect_to @invoice, notice: "Invoice was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @invoice.update(invoice_params)
      redirect_to @invoice, notice: "Invoice was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @invoice.destroy
    redirect_to invoices_path, notice: "Invoice was successfully deleted."
  end

  def dashboard
    @totals_by_month = Invoice
      .where(c_invoice_close_date: 12.months.ago.beginning_of_month..Time.zone.today.end_of_month)
      .group("DATE_TRUNC('month', c_invoice_close_date)")
      .sum(:amount_due)
      .sort_by { |month, _| month }

    customer_name_sql = "COALESCE(customers.name, invoices.customer, 'Unknown')"
    @totals_by_customer = Invoice
      .left_joins(:customer)
      .group(customer_name_sql)
      .sum(:amount_due)
      .sort_by { |_, total| -total }
      .first(10)
  end

  # Picker and exports share the same filtering so everyone sees the same rows
  def picker
    month_date, month_range = month_range_from_params

    @months         = (1..12).map { |i| [ i, MONTHS_SHORT[i] ] }
    @selected_month = month_date.month
    @customer       = params[:customer].to_s.strip

    invoices_scope = picker_scope(month_range: month_range, customer_query: @customer)

    @invoices = invoices_scope.map do |invoice|
      company_group = invoice.display_customer_name || "UNKNOWN"

      {
        invoice_number:    invoice.invoice_number,
        customer:          company_group,
        amount:            invoice.item_total.to_f,
        adjustment_amount: invoice.adjustment_total.to_f,
        total_amount:      invoice.amount_due.to_f,
        company_group:     company_group,
        selected:          false
      }
    end

    @excel_report       = params[:excel_report]
    @excel_report_link  = params[:excel_report_link]
    @finance_report     = params[:finance_report]
    @finance_report_link = params[:finance_report_link]
  end

  # CSV download to mirror the picker results; GET so links can trigger it without CSRF fuss
  def picker_export
    month_date, month_range = month_range_from_params
    customer_query = params[:customer].to_s.strip
    invoices = picker_scope(month_range: month_range, customer_query: customer_query).includes(:customer)

    csv = CSV.generate(headers: true) do |csv_data|
      csv_data << [
        "Invoice Number",
        "Customer Name",
        "Company Group",
        "Sage Code",
        "Close Date",
        "Item Total",
        "Adjustment Total",
        "Amount Due"
      ]

      invoices.each do |invoice|
        csv_data << [
          invoice.invoice_number,
          invoice.display_customer_name,
          invoice.customer&.c_company_group,
          invoice.customer&.c_sage_code,
          invoice.c_invoice_close_date&.strftime("%Y-%m-%d"),
          invoice.item_total.to_f,
          invoice.adjustment_total.to_f,
          invoice.amount_due.to_f
        ]
      end
    end

    send_data csv,
              type: "text/csv",
              filename: "invoices-#{month_date.strftime('%Y-%m')}.csv"
  end

  # Summarised CSV for Sage import; still GET so download buttons can just link
  def sage_export
    month_date, month_range = month_range_from_params
    customer_query = params[:customer].to_s.strip
    scope = picker_scope(month_range: month_range, customer_query: customer_query)

    sage_code_sql = "COALESCE(customers.c_sage_code, 'MISSING_SAGE_CODE')"
    totals_by_sage = scope
      .unscope(:order)
      .group(sage_code_sql)
      .sum(:amount_due)

    csv = CSV.generate(headers: true) do |csv_data|
      csv_data << [ "Sage Code", "Total Amount Due" ]
      totals_by_sage.each do |code, total|
        csv_data << [ code.presence || "MISSING_SAGE_CODE", total.to_f ]
      end
    end

    send_data csv,
              type: "text/csv",
              filename: "sage-totals-#{month_date.strftime('%Y-%m')}.csv"
  end

  def validate
    month = params[:month].to_i
    invoice_numbers = Array(params[:invoice_numbers]).map(&:to_s)

    if invoice_numbers.empty?
      redirect_to picker_path(month_num: month), alert: "Please select at least one invoice."
      return
    end

    @summary    = InvoiceValidator.call(invoice_numbers: invoice_numbers, month: month)
    @month_name = MONTHS_SHORT[month]
    @selected_month = month

    render :result_validator
  end

  def generate_kpi
    # POST because we write a file on disk rather than just streaming a GET
    month = params[:month].to_i
    name  = "KPI Summary - #{MONTHS_SHORT[month]} #{Time.zone.now.year}.xlsx"

    path = Rails.root.join("public", "report-files", name)
    FileUtils.mkdir_p(path.dirname)
    File.binwrite(path, "WIP: add generator bytes")

    redirect_to picker_path(month_num: month, excel_report: name)
  end

  def generate_finance
    # Same idea as KPI: creating a file is treated as a side effect, so keep it POST
    month = params[:month].to_i
    name  = "Finance_Report_#{MONTHS_SHORT[month]}_#{Time.zone.now.year}.xlsx"

    path = Rails.root.join("public", "report-files", name)
    FileUtils.mkdir_p(path.dirname)
    File.binwrite(path, "WIP: add generator bytes")

    redirect_to picker_path(month_num: month, finance_report: name)
  end

  def reports
    @items = []
    dir = Rails.root.join("public", "report-files")
    return unless Dir.exist?(dir)

    Dir.glob(dir.join("*.xlsx")).each do |file|
      stat = File.stat(file)
      @items << {
        name:     File.basename(file),
        modified: stat.mtime,
        size:     format("%.1f KB", stat.size / 1024.0)
      }
    end

    @items.sort_by! { |i| i[:modified] }.reverse!
  end

  private

  def set_invoice
    @invoice = Invoice.find(params[:id])
  end

  def load_customers
    @customers = Customer.order(:name)
  end

  def month_range_from_params
    month_param = params[:month].presence

    month_date =
      begin
        month_param ? Date.strptime(month_param, "%Y-%m") : nil
      rescue ArgumentError
        nil
      end

    unless month_date
      month_date =
        begin
          month_num = params[:month_num].to_i
          month_num = Time.zone.today.month unless (1..12).cover?(month_num)
          Date.new(Time.zone.today.year, month_num, 1)
        rescue ArgumentError
          Time.zone.today.to_date.beginning_of_month
        end
    end

    month_date = month_date.beginning_of_month
    [ month_date, month_date.beginning_of_month..month_date.end_of_month ]
  end

  def picker_scope(month_range:, customer_query:)
    name_expr = lowered_customer_name
    scope = Invoice.left_joins(:customer)
                   .where.not(c_invoice_close_date: nil)
                   .where(c_invoice_close_date: month_range)

    if customer_query.present?
      scope = scope.where(name_expr.matches("%#{customer_query.downcase}%"))
    end

    scope.order(name_expr.asc, :invoice_number)
  end

  def coalesced_customer_name_arel
    @coalesced_customer_name_arel ||= begin
      invoices = Invoice.arel_table
      customers = Customer.arel_table
      Arel::Nodes::NamedFunction.new(
        "COALESCE",
        [
          customers[:name],
          invoices[:customer],
          Arel::Nodes.build_quoted("")
        ]
      )
    end
  end

  def lowered_customer_name
    @lowered_customer_name ||= Arel::Nodes::NamedFunction.new("LOWER", [ coalesced_customer_name_arel ])
  end

  def invoice_params
    # Permit both the new FK and the legacy string while we transition
    permitted = params.require(:invoice).permit(
      :invoice_number,
      :customer_id,
      :customer_name,
      :customer,
      :c_invoice_close_date,
      :item_total,
      :adjustment_total,
      :amount_due,
      :contract_number
    )

    permitted[:customer_name] ||= permitted.delete(:customer) if permitted[:customer].present?
    permitted
  end
end
