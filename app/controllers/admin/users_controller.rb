class Admin::UsersController < ApplicationController
  layout "admin"

  before_action :set_user, only: [ :edit, :update, :destroy, :disable, :enable, :invite, :reset_password ]

  def index
    @search_query = params[:search]
    @status_filter = params[:status] || "all"

    @users = AdminUser.includes(:agency, :roles).order(created_at: :desc)

    if @search_query.present?
      @users = @users.where("name ILIKE ? OR email ILIKE ?", "%#{@search_query}%", "%#{@search_query}%")
    end

    if @status_filter.present? && @status_filter != "all"
      @users = @users.where(status: @status_filter)
    end

    @users = @users.page(params[:page]).per(5)
  end

  def new
    @user = AdminUser.new
  end

  def create
    @user = AdminUser.new(user_params)
    @user.status = "inactive"

    @user.skip_password_validation = true if @user.password.blank?

    if @user.save
      if user_params[:role_ids].present?
        @user.assign_roles(user_params[:role_ids])
      end

      # Send invite email with password set link
      AdminUserMailer.invite(@user).deliver_later
      redirect_to admin_users_path, notice: "User invited successfully."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    # Skip password validation if password is blank (user doesn't want to change it)
    if user_params[:password].blank?
      @user.skip_password_validation = true
    end

    if @user.update(user_params)
      if user_params[:role_ids].present?
        @user.assign_roles(user_params[:role_ids])
      end
      redirect_to admin_users_path, notice: "User updated successfully."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @user.update(status: "inactive")
    redirect_to admin_users_path, notice: "User disabled."
  end

  def disable
    @user.update(status: "inactive")
    redirect_to admin_users_path, notice: "User disabled."
  end

  def enable
    @user.update(status: "active")
    redirect_to admin_users_path, notice: "User enabled."
  end

  def invite
    AdminUserMailer.invite(@user).deliver_later
    redirect_to admin_users_path, notice: "Invite sent."
  end

  def reset_password
    @user.password = "cleanbooking.io"
    @user.password_confirmation = "cleanbooking.io"

    if @user.save
      # Send email notification about password reset
      AdminUserMailer.password_reset(@user).deliver_later
      redirect_to admin_users_path, notice: "Password reset to default for #{@user.name}."
    else
      redirect_to admin_users_path, alert: "Failed to reset password for #{@user.name}."
    end
  end

  private

  def set_user
    @user = find_admin_user_by_obfuscated_id(params[:id])
  end

  def find_admin_user_by_obfuscated_id(id_or_obfuscated_id)
    # Handle obfuscated IDs
    if id_or_obfuscated_id.is_a?(String) && !id_or_obfuscated_id.match?(/^\d+$/)
      # Try to find by obfuscated ID
      decoded_id = IdObfuscator.decode(id_or_obfuscated_id)
      AdminUser.find(decoded_id)
    else
      # Use regular ID
      AdminUser.find(id_or_obfuscated_id)
    end
  rescue ArgumentError, ActiveRecord::RecordNotFound
    # Handle invalid obfuscated ID or not found
    raise ActiveRecord::RecordNotFound, "Couldn't find AdminUser"
  end

  def user_params
    params.require(:admin_user).permit(:name, :email, :password, :password_confirmation, :status, :agency_id, role_ids: [])
  end
end
