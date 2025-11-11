class InvoicesController < ApplicationController
  before_action :require_login!

  MONTHS_SHORT = {
    1=>'Jan',2=>'Feb',3=>'Mar',4=>'Apr',5=>'May',6=>'Jun',
    7=>'Jul',8=>'Aug',9=>'Sep',10=>'Oct',11=>'Nov',12=>'Dec'
  }.freeze

  def picker
    month = (params[:month_num] || Time.zone.now.month).to_i
    customer = params[:customer].presence
    @months = (1..12).map { |i| [i, MONTHS_SHORT[i]] }
    @selected_month = month
    @customer = customer
    @invoices = InvoiceFetcher.call(month_num: month, customer: customer)
  end

  def validate
    month = params[:month].to_i
    invoice_numbers = Array(params[:invoice_numbers]).map(&:to_s)
    if invoice_numbers.empty?
      redirect_to picker_path(month_num: month), alert: 'Please select at least one invoice.'
      return
    end
    @summary = InvoiceValidator.call(invoice_numbers: invoice_numbers, month: month)
    @month_name = MONTHS_SHORT[month]
    render :result_validator
  end

  def generate_kpi
    month = params[:month].to_i
    name = "KPI Summary - #{MONTHS_SHORT[month]} #{Time.zone.now.year}.xlsx"
    path = Rails.root.join('public', 'report-files', name)
    FileUtils.mkdir_p(path.dirname)
    File.binwrite(path, 'WIP: add generator bytes')
    redirect_to picker_path(month_num: month, excel_report: name)
  end

  def generate_finance
    month = params[:month].to_i
    name = "Finance_Report_#{MONTHS_SHORT[month]}_#{Time.zone.now.year}.xlsx"
    path = Rails.root.join('public', 'report-files', name)
    FileUtils.mkdir_p(path.dirname)
    File.binwrite(path, 'WIP: add generator bytes')
    redirect_to picker_path(month_num: month, finance_report: name)
  end

  def reports
    @items = []
    dir = Rails.root.join('public', 'report-files')
    return unless Dir.exist?(dir)

    Dir.glob(dir.join('*.xlsx')).each do |file|
      stat = File.stat(file)
      @items << {
        name: File.basename(file),
        modified: stat.mtime,
        size: format('%.1f KB', stat.size / 1024.0)
      }
    end
    @items.sort_by! { |i| i[:modified] }.reverse!
  end
end
