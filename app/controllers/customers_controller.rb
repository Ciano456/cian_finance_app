# ============================================
# Student Name: Cian O'Connor
# Student Email: x22109668@student.ncirl.ie
# Student Number: 22109668
# ============================================

class CustomersController < ApplicationController
  before_action :require_login!
  before_action :set_customer, only: %i[show edit update destroy]

  def index
    @customers = Customer.order(:c_company_group, :name)
  end

  def show
  end

  def new
    @customer = Customer.new
  end

  def create
    @customer = Customer.new(customer_params)
    if @customer.save
      redirect_to @customer, notice: "Customer was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @customer.update(customer_params)
      redirect_to @customer, notice: "Customer was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @customer.destroy
    redirect_to customers_path, notice: "Customer was successfully deleted."
  end

  private

  def set_customer
    @customer = Customer.find(params[:id])
  end

  def customer_params
    params.require(:customer).permit(
      :name,
      :c_company_group,
      :c_company_email,
      :c_legal_entity,
      :c_sage_code
    )
  end
end
