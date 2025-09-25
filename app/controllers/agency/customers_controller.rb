class Agency::CustomersController < ApplicationController
  layout "agency"
  before_action :set_agency
  before_action :set_customer, only: [ :show, :edit, :update, :destroy ]

  def index
    @customers = @agency.customers
                       .includes(:bookings)
                       .search(params[:search])
                       .filter_by_status(params[:status])
                       .page(params[:page])
                       .per(10)
                       .order(created_at: :desc)

    # Pre-load data for other tabs to avoid loading delays
    @cleaners = @agency.cleaners
                       .search(params[:search])
                       .filter_by_status(params[:status])
                       .page(params[:page])
                       .per(10)
                       .order(created_at: :desc)

    @users = @agency.admin_users
                   .search(params[:search])
                   .filter_by_status(params[:status])
                   .page(params[:page])
                   .per(10)
                   .order(created_at: :desc)
  end

  def show
    @bookings = @customer.bookings.includes(:cleaner).order(created_at: :desc)
    @total_spent = @customer.bookings.sum(:total_price)
  end

  def new
    @customer = @agency.customers.build
  end

  def create
    @customer = @agency.customers.build(customer_params)

    # Process avatar file upload
    if params[:customer][:avatar].present? && params[:customer][:avatar].respond_to?(:content_type)
      uploaded_file = params[:customer][:avatar]
      if uploaded_file.content_type.start_with?("image/")
        # Convert file to data URL
        file_content = uploaded_file.read
        base64_content = Base64.strict_encode64(file_content)
        data_url = "data:#{uploaded_file.content_type};base64,#{base64_content}"
        @customer.avatar_url = data_url
      end
    end

    if @customer.save
      redirect_to agency_customers_path, notice: "Customer created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    # Process avatar file upload or removal
    if params[:remove_avatar] == "true"
      @customer.avatar_url = nil
    elsif params[:customer][:avatar].present? && params[:customer][:avatar].respond_to?(:content_type)
      uploaded_file = params[:customer][:avatar]
      if uploaded_file.content_type.start_with?("image/")
        # Convert file to data URL
        file_content = uploaded_file.read
        base64_content = Base64.strict_encode64(file_content)
        data_url = "data:#{uploaded_file.content_type};base64,#{base64_content}"
        @customer.avatar_url = data_url
      end
    end

    if @customer.update(customer_params)
      redirect_to agency_customers_path, notice: "Customer updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @customer.destroy
    redirect_to agency_customers_path, notice: "Customer deleted successfully."
  end

  def lookup
    email = params[:email]
    customer = @agency.customers.find_by(email: email)

    if customer
      render json: {
        found: true,
        first_name: customer.first_name || "",
        last_name: customer.last_name || "",
        email: customer.email
      }
    else
      render json: { found: false }
    end
  end

  def tab_data
    tab = params[:tab]

    case tab
    when "customers"
      @customers = @agency.customers
                         .includes(:bookings)
                         .search(params[:search])
                         .filter_by_status(params[:status])
                         .page(params[:page])
                         .per(10)
                         .order(created_at: :desc)
      render partial: "customers_table", locals: { customers: @customers }
    when "cleaners"
      @cleaners = @agency.cleaners
                        .search(params[:search])
                        .filter_by_status(params[:status])
                        .page(params[:page])
                        .per(10)
                        .order(created_at: :desc)
      render partial: "cleaners_table", locals: { cleaners: @cleaners }
    when "users"
      @users = @agency.admin_users
                     .search(params[:search])
                     .filter_by_status(params[:status])
                     .page(params[:page])
                     .per(10)
                     .order(created_at: :desc)
      render partial: "users_table", locals: { users: @users }
    else
      render plain: "Invalid tab", status: :bad_request
    end
  end

  private

  def set_agency
    @agency = Agency.find_by(subdomain: request.subdomain)
    redirect_to root_path unless @agency
  end

  def set_customer
    # Handle obfuscated IDs
    if params[:id].is_a?(String) && !params[:id].match?(/^\d+$/)
      # Try to find by obfuscated ID
      decoded_id = IdObfuscator.decode(params[:id])
      @customer = @agency.customers.find(decoded_id)
    else
      # Use regular ID
      @customer = @agency.customers.find(params[:id])
    end
  rescue ArgumentError, ActiveRecord::RecordNotFound
    # Handle invalid obfuscated ID or not found
    raise ActiveRecord::RecordNotFound, "Couldn't find Customer"
  end

  def customer_params
    params.require(:customer).permit(:first_name, :last_name, :email, :phone, :password, :password_confirmation, :address, :city, :state, :zip_code, :active, :notes, :preferred_contact, :avatar_url, preferences: [])
  end
end
