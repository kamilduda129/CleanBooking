class Admin::General::SiteSettingsController < ApplicationController
  layout "admin"

  def index
    @page_title = "Site Settings"
  end
end
