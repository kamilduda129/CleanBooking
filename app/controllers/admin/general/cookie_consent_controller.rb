class Admin::General::CookieConsentController < ApplicationController
  layout "admin"

  def index
    @page_title = "Cookie Consent"
  end
end
