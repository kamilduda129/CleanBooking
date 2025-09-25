class Admin::Frontend::TestimonialsController < ApplicationController
  layout "admin"

  def index
    @page_title = "Testimonials"
  end
end
