class Admin::Frontend::BlogCategoryController < ApplicationController
  layout "admin"

  def index
    @page_title = "Blog Category"
  end
end
