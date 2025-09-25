class Admin::Frontend::SeoSettingsController < ApplicationController
  layout "admin"

  def index
    @page_title = "SEO Settings"
  end
end
