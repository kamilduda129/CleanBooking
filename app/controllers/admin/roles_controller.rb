class Admin::RolesController < ApplicationController
  layout "admin"
  before_action :set_role, only: [ :show, :edit, :update, :destroy ]

  def index
    @page_title = "Roles"
    @search_query = params[:search]
    @status_filter = params[:status]

    @roles = Role.all

    if @search_query.present?
      @roles = @roles.where("name ILIKE ? OR description ILIKE ?",
                           "%#{@search_query}%", "%#{@search_query}%")
    end

    if @status_filter.present? && @status_filter != "all"
      case @status_filter
      when "preset"
        @roles = @roles.preset
      when "custom"
        @roles = @roles.custom
      end
    end

    @roles = @roles.page(params[:page]).per(5)
  end

  def show
    @page_title = "Role Details"
  end

  def new
    @page_title = "Create Role"
    @role = Role.new
  end

  def create
    @role = Role.new(role_params)
    @role.is_preset = false # Custom roles are never preset

    if @role.save
      redirect_to admin_roles_path, notice: "Role created successfully."
    else
      @page_title = "Create Role"
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @page_title = "Edit Role"

    if request.xhr?
      render layout: false
    end
  end

  def update
    if @role.update(role_params)
      redirect_to admin_roles_path, notice: "Role updated successfully."
    else
      @page_title = "Edit Role"
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @role.can_be_deleted?
      @role.destroy
      redirect_to admin_roles_path, notice: "Role deleted successfully."
    else
      if @role.is_preset
        redirect_to admin_roles_path, alert: "Cannot delete preset roles."
      else
        redirect_to admin_roles_path, alert: "Cannot delete role '#{@role.name}' because #{@role.admin_users_count} admin user(s) are currently assigned to it."
      end
    end
  end

  def admin_users_using_role
    @role = find_role_by_obfuscated_id(params[:id])
    @admin_users = @role.admin_users
    @page_title = "Admin Users with #{@role.name} Role"
  end

  private

  def set_role
    @role = find_role_by_obfuscated_id(params[:id])
  end

  def find_role_by_obfuscated_id(id_or_obfuscated_id)
    # Handle obfuscated IDs
    if id_or_obfuscated_id.is_a?(String) && !id_or_obfuscated_id.match?(/^\d+$/)
      # Try to find by obfuscated ID
      decoded_id = IdObfuscator.decode(id_or_obfuscated_id)
      Role.find(decoded_id)
    else
      # Use regular ID
      Role.find(id_or_obfuscated_id)
    end
  rescue ArgumentError, ActiveRecord::RecordNotFound
    # Handle invalid obfuscated ID or not found
    raise ActiveRecord::RecordNotFound, "Couldn't find Role"
  end

  def role_params
    permissions = {}

    if params[:permissions].present?
      params[:permissions].each do |permission|
        permissions[permission] = true
      end
    end

    role_data = params.require(:role).permit(:name, :description)
    role_data[:permissions] = permissions

    role_data
  end
end
