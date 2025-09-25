class Admin::CacheController < ApplicationController
  layout "admin"

  def index
    @page_title = "Clear Cache"
  end
end
