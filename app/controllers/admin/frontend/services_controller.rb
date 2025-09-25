class Admin::Frontend::ServicesController < ApplicationController
  layout "admin"

  def index
    @page_title = "Services"
  end
end
