class Agency::BookingsController < ApplicationController
  layout "agency"
  before_action :set_agency

  def index
    @status = params[:status]
    @query = params[:q]

    bookings = @agency.bookings.includes(:customer, :service, :cleaner)

    bookings = bookings.where(status: @status) if @status.present?

    if @query.present?
      bookings = bookings.joins(:customer, :service)
        .where("customers.first_name ILIKE :q OR customers.last_name ILIKE :q OR customers.email ILIKE :q OR services.name ILIKE :q OR bookings.id::text ILIKE :q", q: "%#{@query}%")
    end

    @bookings = bookings.page(params[:page]).per(10)
  end

  def new
    @booking = @agency.bookings.new
    @customers = @agency.customers
    @services = @agency.services
    @cleaners = @agency.cleaners
  end

  def create
    customer_params = params[:booking].slice(:customer_email, :customer_first_name, :customer_last_name)

    customer = @agency.customers.find_by(email: customer_params[:customer_email])
    if customer.nil?
      customer = @agency.customers.create(
        agency_id: @agency.id,
        email: customer_params[:customer_email],
        first_name: customer_params[:customer_first_name],
        last_name: customer_params[:customer_last_name],
        password: SecureRandom.hex(8)
      )
    end

    @booking = @agency.bookings.new(booking_params.except(:customer_email, :customer_first_name, :customer_last_name))
    @booking.customer = customer
    service_identifier = booking_params[:type_of_service]
    @booking.service = @agency.services.find_by(slug: service_identifier) || @agency.services.find_by(id: service_identifier)
    @booking.cleaner_id ||= Cleaner.first&.id
    @booking.status = "pending"

    # Calculate total price
    @booking.total_price = calculate_total_price(@booking)

    if @booking.save
      redirect_to agency_bookings_path, notice: "Booking created successfully."
    else
      @customers = @agency.customers
      @services = @agency.services
      @cleaners = @agency.cleaners
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @booking = find_booking_by_obfuscated_id(params[:id])
    # Populate virtual fields for the form
    @booking.customer_email = @booking.customer&.email
    @booking.customer_first_name = @booking.customer&.first_name
    @booking.customer_last_name = @booking.customer&.last_name
    @customers = @agency.customers
    @services = @agency.services
    @cleaners = @agency.cleaners
  end

  def update
    @booking = find_booking_by_obfuscated_id(params[:id])

    if params[:booking][:customer_email].present? || params[:booking][:customer_first_name].present? || params[:booking][:customer_last_name].present?
      customer = @booking.customer
      customer.email = params[:booking][:customer_email] if params[:booking][:customer_email].present?
      if params[:booking][:customer_first_name].present?
        customer.first_name = params[:booking][:customer_first_name]
      end
      if params[:booking][:customer_last_name].present?
        customer.last_name = params[:booking][:customer_last_name]
      end
      customer.save!
    end

    # Update booking attributes
    booking_attributes = booking_params.except(:customer_email, :customer_first_name, :customer_last_name)

    # Assign service if type_of_service is provided
    if booking_params[:type_of_service].present?
      service_identifier = booking_params[:type_of_service]
      @booking.service = @agency.services.find_by(slug: service_identifier) || @agency.services.find_by(id: service_identifier)
    end

    # Calculate total price
    @booking.assign_attributes(booking_attributes)
    @booking.total_price = calculate_total_price(@booking)

    if @booking.save
      redirect_to agency_bookings_path, notice: "Booking updated successfully."
    else
      @customers = @agency.customers
      @services = @agency.services
      @cleaners = @agency.cleaners
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @booking = find_booking_by_obfuscated_id(params[:id])
    @booking.destroy
    redirect_to agency_bookings_path, notice: "Booking deleted successfully."
  end

  private

  def set_agency
    @agency = Agency.find_by(subdomain: request.subdomain)
    unless @agency
      redirect_to root_path, alert: "Agency not found for this subdomain." and return
    end
  end

  def find_booking_by_obfuscated_id(id_or_obfuscated_id)
    # Handle obfuscated IDs
    if id_or_obfuscated_id.is_a?(String) && !id_or_obfuscated_id.match?(/^\d+$/)
      # Try to find by obfuscated ID
      decoded_id = IdObfuscator.decode(id_or_obfuscated_id)
      @agency.bookings.find(decoded_id)
    else
      # Use regular ID
      @agency.bookings.find(id_or_obfuscated_id)
    end
  rescue ArgumentError, ActiveRecord::RecordNotFound
    # Handle invalid obfuscated ID or not found
    raise ActiveRecord::RecordNotFound, "Couldn't find Booking"
  end

  def booking_params
    params.require(:booking).permit(
      :customer_email, :customer_first_name, :customer_last_name,
      :where_address, :where_city, :where_state, :where_zip, :where_phone,
      :scheduled_date, :scheduled_hour, :scheduled_minute, :scheduled_period, :timezone,
      :frequency_of_service, :type_of_service, :total_sq_ft, :total_bedrooms, :total_bathrooms, :dirt_code,
      :load_of_laundry, :dishes, :duration_option, :discount_code, :price_adjustment, :price_adjustment_comment, :tip, :payment_method,
      :assignment_type, :team_id, :cleaner_id, :price_final, :extras, :total_price, :checklist,
      checklist: []
    )
  end

  def calculate_total_price(booking)
    base_price = 0

    # Base price from service - use a default if service is nil
    if booking.service&.price
      base_price = booking.service.price
    else
      # Default base price if no service is assigned
      base_price = 50.0
    end

    # Add duration multiplier
    if booking.duration_option.present?
      # Parse duration from "HH:MM" format
      duration_hours = case booking.duration_option
      when "01:00" then 1
      when "02:00" then 2
      when "03:00" then 3
      when "04:00" then 4
      else 1
      end
      base_price *= duration_hours
    end

    # Add extras
    extras_price = 0
    if booking.extras.present?
      extras_array = booking.extras.split(",").map(&:strip)
      extras_price = extras_array.length * 10 # $10 per extra
    end

    # Add checklist items
    checklist_price = 0
    if booking.checklist.present?
      checklist_array = booking.checklist.split(",").map(&:strip)
      checklist_price = checklist_array.length * 5 # $5 per checklist item
    end

    # Add tip
    tip_amount = booking.tip.to_f

    # Add price adjustment
    adjustment = booking.price_adjustment.to_f

    # Calculate final price
    total = base_price + extras_price + checklist_price + tip_amount + adjustment

    # Apply discount if any
    if booking.discount_code.present?
      # Simple 10% discount for demo purposes
      total *= 0.9
    end

    total.round(2)
  end
end
