class Admin::PaymentGatewayController < ApplicationController
  layout "admin"

  def index
    @page_title = "Payment Gateway"
  end
end
