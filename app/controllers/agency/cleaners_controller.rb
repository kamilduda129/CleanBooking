class Agency::CleanersController < ApplicationController
  layout "agency"
  before_action :set_agency
  before_action :set_cleaner, only: [ :show, :edit, :update, :destroy ]

  def index
    @query = params[:q]
    @status = params[:status]

    cleaners = @agency.cleaners

    cleaners = cleaners.where("first_name ILIKE :q OR last_name ILIKE :q OR email ILIKE :q", q: "%#{@query}%") if @query.present?
    cleaners = cleaners.where(status: @status) if @status.present?

    @cleaners = cleaners.order(:first_name, :last_name).page(params[:page]).per(6)
  end

  def show
  end

  def new
    @cleaner = @agency.cleaners.new
  end

  def create
    @cleaner = @agency.cleaners.new(cleaner_params)

    # Generate password if not provided
    @cleaner.password = SecureRandom.hex(8) if @cleaner.password.blank?
    @cleaner.password_confirmation = @cleaner.password

    # Set default status if not provided
    @cleaner.status ||= "active"

    # Process skills
    if params[:cleaner][:skills].present?
      @cleaner.skills_array = params[:cleaner][:skills]
    end

    # Process availability
    if params[:cleaner][:availability_attributes].present?
      availability_data = {}
      params[:cleaner][:availability_attributes].each do |index, availability|
        if availability[:day].present?
          availability_data[availability[:day]] = {
            start_time: availability[:start_time],
            end_time: availability[:end_time]
          }
        end
      end
      @cleaner.availability_hash = availability_data
    end

    # Process social links
    if params[:cleaner][:social_links_attributes].present?
      social_links_data = {}
      params[:cleaner][:social_links_attributes].each do |index, social_link|
        if social_link[:platform].present? && social_link[:url].present?
          social_links_data[social_link[:platform]] = social_link[:url]
        end
      end
      @cleaner.social_links_hash = social_links_data
    end

    # Process avatar file upload or removal
    if params[:remove_avatar] == "true"
      @cleaner.avatar_url = nil
    elsif params[:cleaner][:avatar].present? && params[:cleaner][:avatar].respond_to?(:content_type)
      uploaded_file = params[:cleaner][:avatar]
      if uploaded_file.content_type.start_with?("image/")
        # Convert file to data URL
        file_content = uploaded_file.read
        base64_content = Base64.strict_encode64(file_content)
        data_url = "data:#{uploaded_file.content_type};base64,#{base64_content}"
        @cleaner.avatar_url = data_url
      end
    end

    if @cleaner.save
      redirect_to agency_cleaners_path, notice: "Cleaner created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    # Process skills
    if params[:cleaner][:skills].present?
      @cleaner.skills_array = params[:cleaner][:skills]
    end

    # Process availability
    if params[:cleaner][:availability_attributes].present?
      availability_data = {}
      params[:cleaner][:availability_attributes].each do |index, availability|
        if availability[:day].present?
          availability_data[availability[:day]] = {
            start_time: availability[:start_time],
            end_time: availability[:end_time]
          }
        end
      end
      @cleaner.availability_hash = availability_data
    end

    # Process social links
    if params[:cleaner][:social_links_attributes].present?
      social_links_data = {}
      params[:cleaner][:social_links_attributes].each do |index, social_link|
        if social_link[:platform].present? && social_link[:url].present?
          social_links_data[social_link[:platform]] = social_link[:url]
        end
      end
      @cleaner.social_links_hash = social_links_data
    end

    # Process avatar file upload or removal
    if params[:remove_avatar] == "true"
      @cleaner.avatar_url = nil
    elsif params[:cleaner][:avatar].present? && params[:cleaner][:avatar].respond_to?(:content_type)
      uploaded_file = params[:cleaner][:avatar]
      if uploaded_file.content_type.start_with?("image/")
        # Convert file to data URL
        file_content = uploaded_file.read
        base64_content = Base64.strict_encode64(file_content)
        data_url = "data:#{uploaded_file.content_type};base64,#{base64_content}"
        @cleaner.avatar_url = data_url
      end
    end

    if @cleaner.update(cleaner_params)
      redirect_to agency_cleaners_path, notice: "Cleaner updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @cleaner.bookings.exists?
      redirect_to agency_cleaners_path, alert: "Cannot delete cleaner with existing bookings."
    else
      @cleaner.destroy
      redirect_to agency_cleaners_path, notice: "Cleaner deleted successfully."
    end
  end

  private

  def set_agency
    @agency = Agency.find_by(subdomain: request.subdomain)
    redirect_to root_path unless @agency
  end

  def set_cleaner
    # Handle obfuscated IDs
    if params[:id].is_a?(String) && !params[:id].match?(/^\d+$/)
      # Try to find by obfuscated ID
      decoded_id = IdObfuscator.decode(params[:id])
      @cleaner = @agency.cleaners.find(decoded_id)
    else
      # Use regular ID
      @cleaner = @agency.cleaners.find(params[:id])
    end
  rescue ArgumentError, ActiveRecord::RecordNotFound
    # Handle invalid obfuscated ID or not found
    raise ActiveRecord::RecordNotFound, "Couldn't find Cleaner"
  end

  def cleaner_params
    params.require(:cleaner).permit(
      :first_name, :last_name, :email, :phone, :bio, :status, :avatar_url,
      :address, :city, :state, :zip_code, :hourly_rate
    )
  end
end
