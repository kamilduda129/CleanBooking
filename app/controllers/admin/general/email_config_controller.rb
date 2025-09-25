class Admin::General::EmailConfigController < ApplicationController
  layout "admin"

  def index
    @page_title = "Email Config"
  end
end
