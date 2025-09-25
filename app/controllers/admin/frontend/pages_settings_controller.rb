class Admin::Frontend::PagesSettingsController < ApplicationController
  layout "admin"

  def index
    @page_title = "Pages Settings"
  end
end
