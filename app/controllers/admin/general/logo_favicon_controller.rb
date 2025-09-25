class Admin::General::LogoFaviconController < ApplicationController
  layout "admin"

  def index
    @page_title = "Logo & Favicon"
  end
end
