class Admin::PackagesController < ApplicationController
  layout "admin"

  def index
      @page_title = "Packages"
      @search_query = params[:search]
      @status_filter = params[:status]
      @featured_filter = params[:featured]

      @packages = Package.all

      @packages = @packages.search(@search_query) if @search_query.present?

      @packages = @packages.where(status: @status_filter) if @status_filter.present? && @status_filter != "all"

      @packages = @packages.page(params[:page]).per(5)
  end

  def new
      @page_title = "Create Package"
      @package = Package.new
  end

  def create
      @package = Package.new(package_params.except(:service_limit, :blog_limit, :project_limit, :team_member_limit))

      @package.feature_matrix = {
        "service_limit" => params[:package][:service_limit],
        "blog_limit" => params[:package][:blog_limit],
        "project_limit" => params[:package][:project_limit],
        "team_member_limit" => params[:package][:team_member_limit]
      }

      stripe_product = Stripe::Product.create(name: @package.name)

      price = params[:package][:price].to_f
      duration = params[:package][:duration]
      price_cents = (price * 100).to_i

      stripe_price = Stripe::Price.create(
          product: stripe_product.id,
          unit_amount: price_cents,
          currency: "usd",
          recurring: { interval: duration }
      )

      @package.stripe_product_id = stripe_product.id
      @package.stripe_price_id = stripe_price.id
      @package.price = price
      @package.duration = duration

      @package.status ||= "active"

      if @package.save
          redirect_to admin_packages_path, notice: "Package created and synced with Stripe"
      else
          render :new, status: :unprocessable_entity
      end
  rescue Stripe::StripeError => e
      @package.errors.add(:base, "Stripe error: #{e.message}")
      render :new, status: :unprocessable_entity
  end

  def edit
      @page_title = "Edit Package"
      @package = find_package_by_obfuscated_id(params[:id])
  end

  def update
      @package = find_package_by_obfuscated_id(params[:id])

      if @package.update(package_params.except(:service_limit, :blog_limit, :project_limit, :team_member_limit))
          @package.feature_matrix = {
              "service_limit" => params[:package][:service_limit],
              "blog_limit" => params[:package][:blog_limit],
              "project_limit" => params[:package][:project_limit],
              "team_member_limit" => params[:package][:team_member_limit]
          }
          @package.save
          redirect_to admin_packages_path, notice: "Package updated successfully"
      else
          render :edit, status: :unprocessable_entity
      end
  rescue Stripe::StripeError => e
      @package.errors.add(:base, "Stripe error: #{e.message}")
      render :edit, status: :unprocessable_entity
  end

  def destroy
      @package = find_package_by_obfuscated_id(params[:id])

      # Check if any agencies are using this package
      agencies_using_package = Agency.where(package_id: @package.id)

      if agencies_using_package.exists?
          agency_count = agencies_using_package.count
          redirect_to admin_packages_path,
                     alert: "Cannot delete package '#{@package.name}' because #{agency_count} #{'agency'.pluralize(agency_count)} #{agency_count == 1 ? 'is' : 'are'} currently using it. Please reassign these agencies to a different package first."
      else
          # If no agencies are using it, we can safely delete it
          @package.destroy!
          redirect_to admin_packages_path, notice: "Package '#{@package.name}' has been deleted successfully"
      end
  end

  def agencies_using_package
      @package = find_package_by_obfuscated_id(params[:id])
      @agencies = @package.agencies_using_package
      @page_title = "Agencies using #{@package.name}"
  end

  private

  def package_params
      params.require(:package).permit(
          :name, :description, :status, :price, :duration,
          :service_limit, :blog_limit, :project_limit, :team_member_limit,
          :custom_domain, :multiple_theme, :support, :qr_code,
          :facebook_pixel, :google_analytics, :is_featured, :stripe_price_id
      )
  end

  def find_package_by_obfuscated_id(id_or_obfuscated_id)
    # Handle obfuscated IDs
    if id_or_obfuscated_id.is_a?(String) && !id_or_obfuscated_id.match?(/^\d+$/)
      # Try to find by obfuscated ID
      decoded_id = IdObfuscator.decode(id_or_obfuscated_id)
      Package.find(decoded_id)
    else
      # Use regular ID
      Package.find(id_or_obfuscated_id)
    end
  rescue ArgumentError, ActiveRecord::RecordNotFound
    # Handle invalid obfuscated ID or not found
    raise ActiveRecord::RecordNotFound, "Couldn't find Package"
  end
end
