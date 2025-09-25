class Admin::Frontend::HeroSectionController < ApplicationController
  layout "admin"

  def index
    @page_title = "Hero Section"
  end
end
