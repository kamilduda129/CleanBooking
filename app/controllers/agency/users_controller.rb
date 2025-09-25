class Agency::UsersController < ApplicationController
  layout "agency"
  before_action :set_agency
  before_action :set_user, only: [ :show, :edit, :update, :destroy ]

  def index
    @users = @agency.admin_users
                    .search(params[:search])
                    .filter_by_status(params[:status])
                    .page(params[:page])
                    .per(10)
                    .order(created_at: :desc)
  end

  def show
  end

  def new
    @user = @agency.admin_users.build
  end

  def create
    @user = @agency.admin_users.build(user_params)
    @user.skip_password_validation = true

    # Handle avatar upload
    if params[:admin_user][:avatar].present?
      avatar_file = params[:admin_user][:avatar]
      if avatar_file.respond_to?(:read)
        # Convert file to data URL
        content = avatar_file.read
        content_type = avatar_file.content_type
        encoded_content = Base64.strict_encode64(content)
        @user.avatar_url = "data:#{content_type};base64,#{encoded_content}"
      end
    end

    if @user.save
      redirect_to agency_users_path, notice: "User created successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    # Handle avatar upload
    if params[:admin_user][:avatar].present?
      avatar_file = params[:admin_user][:avatar]
      if avatar_file.respond_to?(:read)
        # Convert file to data URL
        content = avatar_file.read
        content_type = avatar_file.content_type
        encoded_content = Base64.strict_encode64(content)
        @user.avatar_url = "data:#{content_type};base64,#{encoded_content}"
      end
    end

    if @user.update(user_params)
      redirect_to agency_users_path, notice: "User updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @user.destroy
    redirect_to agency_users_path, notice: "User deleted successfully."
  end

  private

  def set_agency
    @agency = Agency.find_by(subdomain: request.subdomain)
    redirect_to root_path unless @agency
  end

  def set_user
    # Handle obfuscated IDs
    if params[:id].is_a?(String) && !params[:id].match?(/^\d+$/)
      # Try to find by obfuscated ID
      decoded_id = IdObfuscator.decode(params[:id])
      @user = @agency.admin_users.find(decoded_id)
    else
      # Use regular ID
      @user = @agency.admin_users.find(params[:id])
    end
  rescue ArgumentError, ActiveRecord::RecordNotFound
    # Handle invalid obfuscated ID or not found
    raise ActiveRecord::RecordNotFound, "Couldn't find User"
  end

  def user_params
    permitted_params = params.require(:admin_user).permit(:name, :email, :phone, :status, :avatar)

    # Only allow role assignment if the current user has permission and the role is valid
    if can_assign_role? && valid_role?(params[:admin_user][:role])
      permitted_params[:role] = params[:admin_user][:role]
    end

    permitted_params
  end

  def can_assign_role?
    # Add your authorization logic here
    # For now, we'll allow role assignment in this demo
    # In production, you should check if the current user has permission to assign roles
    true
  end

  def valid_role?(role)
    return false if role.blank?

    # Define allowed roles
    allowed_roles = %w[Super\ Admin Agency\ Admin Manager Dispatcher Customer\ Support]
    allowed_roles.include?(role)
  end
end
