class Admin::Manage::CurrencyController < ApplicationController
  layout "admin"

  def index
    @page_title = "Currency"
  end
end
