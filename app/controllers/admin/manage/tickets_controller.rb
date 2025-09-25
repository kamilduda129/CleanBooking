class Admin::Manage::TicketsController < ApplicationController
  layout "admin"

  def user
    @page_title = "User Tickets"
  end
end
