class Agency::DiscountsController < ApplicationController
  layout "agency"
  before_action :set_agency
  before_action :set_discount, only: [ :show, :edit, :update, :destroy ]

  def index
    @discounts = @agency.discounts
    @discounts = @discounts.where("code ILIKE ?", "%#{params[:search]}%") if params[:search].present?
    @discounts = @discounts.where(status: params[:status]) if params[:status].present? && params[:status] != "all"
    @discounts = @discounts.order(created_at: :desc).page(params[:page]).per(6)
  end

  def show
  end

  def new
    @discount = @agency.discounts.new
    @services = @agency.services
  end

  def create
    @discount = @agency.discounts.new(discount_params)

    # Handle specific services logic
    if params[:discount][:apply_to_all_services] == "true"
      @discount.apply_to_all_services = true
      @discount.applicable_services = []
    else
      @discount.apply_to_all_services = false
      # Parse the JSON string from the hidden input
      if params[:discount][:applicable_services].present?
        begin
          services_array = JSON.parse(params[:discount][:applicable_services])
          @discount.applicable_services = services_array
        rescue JSON::ParserError
          @discount.applicable_services = []
        end
      else
        @discount.applicable_services = []
      end
    end

    if @discount.save
      redirect_to agency_discounts_path, notice: "Discount created successfully."
    else
      @services = @agency.services
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @services = @agency.services
    # Ensure the discount has the correct apply_to_all_services value
    @discount.apply_to_all_services = @discount.apply_to_all_services.nil? ? true : @discount.apply_to_all_services
  end

  def update
    # Handle specific services logic
    if params[:discount][:apply_to_all_services] == "true"
      @discount.apply_to_all_services = true
      @discount.applicable_services = []
    else
      @discount.apply_to_all_services = false
      # Parse the JSON string from the hidden input
      if params[:discount][:applicable_services].present?
        begin
          services_array = JSON.parse(params[:discount][:applicable_services])
          @discount.applicable_services = services_array
        rescue JSON::ParserError
          @discount.applicable_services = []
        end
      else
        @discount.applicable_services = []
      end
    end

    if @discount.update(discount_params.except(:applicable_services))
      redirect_to agency_discounts_path, notice: "Discount updated successfully."
    else
      @services = @agency.services
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @discount.destroy
    redirect_to agency_discounts_path, notice: "Discount deleted successfully."
  end

  private

  def set_agency
    @agency = Agency.find_by(subdomain: request.subdomain)
    redirect_to root_path unless @agency
  end

  def set_discount
    @discount = @agency.discounts.find(params[:id])
  end

  def discount_params
    params.require(:discount).permit(
      :code, :description, :discount_type, :discount_value,
      :minimum_purchase_amount, :total_usage_limit, :usage_limit_per_customer,
      :first_time_customers_only, :starts_at, :expires_at, :status,
      :exclude_sale_services, :apply_to_all_services, applicable_services: []
    )
  end
end
