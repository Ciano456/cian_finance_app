class InvoicesController < ApplicationController
  before_action :require_login!
  before_action :set_invoice, only: %i[show edit update destroy]
  before_action :load_customers, only: %i[new create edit update]

  MONTHS_SHORT = {
    1 => "Jan", 2 => "Feb", 3 => "Mar", 4 => "Apr", 5 => "May", 6 => "Jun",
    7 => "Jul", 8 => "Aug", 9 => "Sep", 10 => "Oct", 11 => "Nov", 12 => "Dec"
  }.freeze

  # =========
  # CRUD ACTIONS
  # =========

  # GET /invoices
  def index
    # use your real columns + association name
    @invoices = Invoice.includes(:customer).order(c_invoice_close_date: :desc)
  end

  # GET /invoices/:id
  def show
  end

  # GET /invoices/new
  def new
    @invoice = Invoice.new
  end

  # POST /invoices
  def create
    @invoice = Invoice.new(invoice_params)
    if @invoice.save
      redirect_to @invoice, notice: "Invoice was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # GET /invoices/:id/edit
  def edit
  end

  # PATCH/PUT /invoices/:id
  def update
    if @invoice.update(invoice_params)
      redirect_to @invoice, notice: "Invoice was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /invoices/:id
  def destroy
    @invoice.destroy
    redirect_to invoices_path, notice: "Invoice was successfully deleted."
  end

  # =========
  # DASHBOARD (Chart.js)
  # =========

  def dashboard
    # Monthly totals (amount_due) over last 12 months
    @totals_by_month = Invoice
      .where(c_invoice_close_date: 12.months.ago.beginning_of_month..Time.zone.today.end_of_month)
      .group("DATE_TRUNC('month', c_invoice_close_date)")
      .sum(:amount_due)
      .sort_by { |month, _| month }

    # Top 10 customers by total amount_due
    customer_name_sql = "COALESCE(customers.name, invoices.customer, 'Unknown')"
    @totals_by_customer = Invoice
      .left_joins(:customer)
      .group(customer_name_sql)
      .sum(:amount_due)
      .sort_by { |_, total| -total }
      .first(10)
  end

  # =========
  # EXISTING PICKER / REPORTS ACTIONS
  # =========

  def picker
    customer_name_sql = "COALESCE(customers.name, invoices.customer, '')"
    month_param = params[:month_num].presence
    month       = month_param.to_i
    month       = Time.zone.now.month unless (1..12).cover?(month)

    @months         = (1..12).map { |i| [ i, MONTHS_SHORT[i] ] }
    @selected_month = month
    @customer       = params[:customer].to_s.strip

    scope = Invoice.left_joins(:customer)
                   .where.not(c_invoice_close_date: nil)
                   .where("EXTRACT(MONTH FROM c_invoice_close_date) = ?", @selected_month)

    if @customer.present?
      scope = scope.where("LOWER(#{customer_name_sql}) LIKE ?", "%#{@customer.downcase}%")
    end

    scope = scope.order(Arel.sql("LOWER(#{customer_name_sql}) ASC"), :invoice_number)

    @invoices = scope.map do |invoice|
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
    month = params[:month].to_i
    name  = "KPI Summary - #{MONTHS_SHORT[month]} #{Time.zone.now.year}.xlsx"

    path = Rails.root.join("public", "report-files", name)
    FileUtils.mkdir_p(path.dirname)
    File.binwrite(path, "WIP: add generator bytes")

    redirect_to picker_path(month_num: month, excel_report: name)
  end

  def generate_finance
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

  def invoice_params
    # matches schema.rb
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
