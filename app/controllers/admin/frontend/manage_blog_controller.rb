class Admin::Frontend::ManageBlogController < ApplicationController
  layout "admin"

  def index
    @page_title = "Manage Blog"
  end
end
