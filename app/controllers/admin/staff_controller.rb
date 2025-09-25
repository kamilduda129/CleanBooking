class Admin::StaffController < ApplicationController
  layout "admin"

  def index
    @page_title = "Manage Staff"
  end
end
