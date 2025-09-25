class Admin::DomainsController < ApplicationController
  layout "admin"

  def index
    @page_title = "Domains Settings"
  end
end
