require "ostruct"

class Admin::AgenciesController < ApplicationController
  layout "admin"

  def index
    @page_title = "Agencies"
    @search_query = params[:search]

    @agencies = Agency.all

    # Filter agencies based on search query
    if @search_query.present?
      @agencies =
        @agencies.where(
          "name ILIKE ? OR owner_email ILIKE ? OR subdomain ILIKE ?",
          "%#{@search_query}%",
          "%#{@search_query}%",
          "%#{@search_query}%"
        )
    end

    @agencies = @agencies.order(created_at: :desc).page(params[:page]).per(5)
  end

  def new
    @page_title = "Create Agency"
    @agency = Agency.new
  end

  def show
    @page_title = "Agency Details"
    @agency = find_agency_by_obfuscated_id(params[:id])
  end

  def edit
    @page_title = "Edit Agency"
    @agency = find_agency_by_obfuscated_id(params[:id])
  end

  def create
    @agency = Agency.new(agency_params)
    @agency.package_id = params[:package_id]

    if @agency.save
      # Only create Stripe integration if Stripe IDs are not provided
      if @agency.package.present? && @agency.stripe_customer_id.blank? && @agency.stripe_subscription_id.blank?
        begin
          if Stripe.api_key.blank?
            raise Stripe::AuthenticationError.new(
                    "Stripe API key not configured",
                    nil
                  )
          end

          stripe_customer =
            Stripe::Customer.create(
              email: @agency.owner_email,
              name: @agency.name,
              metadata: {
                agency_id: @agency.id,
                subdomain: @agency.subdomain
              }
            )

          # Attach a test payment method to the customer
          test_payment_method =
            Stripe::PaymentMethod.create(
              type: "card",
              card: {
                token: "tok_visa"
              }
            )

          # Attach the payment method to the customer
          Stripe::PaymentMethod.attach(
            test_payment_method.id,
            { customer: stripe_customer.id }
          )

          # Set as default payment method
          Stripe::Customer.update(
            stripe_customer.id,
            {
              invoice_settings: {
                default_payment_method: test_payment_method.id
              }
            }
          )

          package = @agency.package

          if package.stripe_product_id.blank?
            raise Stripe::InvalidRequestError.new(
                    "Package has no Stripe product ID",
                    nil
                  )
          end

          stripe_price =
            Stripe::Price
              .list(product: package.stripe_product_id, active: true, limit: 1)
              .data
              .first

          if stripe_price
            stripe_subscription =
              Stripe::Subscription.create(
                customer: stripe_customer.id,
                items: [ { price: stripe_price.id } ],
                metadata: {
                  agency_id: @agency.id,
                  package_name: package.name
                }
              )

            # Update agency with Stripe IDs
            @agency.update!(
              stripe_customer_id: stripe_customer.id,
              stripe_subscription_id: stripe_subscription.id,
              subscription_status: stripe_subscription.status
            )
          else
            raise Stripe::InvalidRequestError.new(
                    "No active price found for product",
                    nil
                  )
          end
        rescue Stripe::StripeError => e
          # Log the error but don't fail the agency creation
          Rails.logger.error "Stripe error creating agency #{@agency.id}: #{e.message}"
          # Update agency with error status
          @agency.update!(
            subscription_status: "error",
            stripe_customer_id: nil,
            stripe_subscription_id: nil
          )
        end
      end

      # Create agency admin user
      if params[:owner_password].present?
        @agency.agency_admins.create!(
          email: @agency.owner_email,
          name: @agency.name + " Owner",
          role: "owner",
          status: "active",
          password: params[:owner_password]
        )
      end

      redirect_to admin_agencies_path, notice: "Agency created successfully."
    else
      @page_title = "Create Agency"
      render :new, status: :unprocessable_entity
    end
  end

  def update
    @agency = find_agency_by_obfuscated_id(params[:id])
    old_package_id = @agency.package_id

    if @agency.update(agency_params)
      # If package changed and agency has a Stripe subscription, update it
      if old_package_id != @agency.package_id &&
           @agency.stripe_subscription_id.present? && @agency.package.present?
        begin
          # Get the new package's Stripe price
          package = @agency.package
          if package.stripe_product_id.blank?
            raise Stripe::InvalidRequestError.new(
                    "Package has no Stripe product ID",
                    nil
                  )
          end

          stripe_price =
            Stripe::Price
              .list(product: package.stripe_product_id, active: true, limit: 1)
              .data
              .first

          if stripe_price
            # Update the Stripe subscription with the new price
            Stripe::Subscription.update(
              @agency.stripe_subscription_id,
              {
                items: [
                  {
                    id:
                      Stripe::Subscription
                        .retrieve(@agency.stripe_subscription_id)
                        .items
                        .data
                        .first
                        .id,
                    price: stripe_price.id
                  }
                ],
                metadata: {
                  agency_id: @agency.id,
                  package_name: package.name
                }
              }
            )

            Rails.logger.info("Stripe subscription updated successfully")
          else
            raise Stripe::InvalidRequestError.new(
                    "No active price found for new package",
                    nil
                  )
          end
        rescue Stripe::StripeError => e
          Rails.logger.error "Stripe error updating subscription: #{e.message}"
          # Continue with the update even if Stripe fails
        end
      end

      redirect_to admin_agency_path(@agency),
                  notice: "Agency updated successfully."
    else
      Rails.logger.info("Update failed: #{@agency.errors.full_messages}")
      @page_title = "Edit Agency"
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @agency = find_agency_by_obfuscated_id(params[:id])
    @agency.destroy
    redirect_to admin_agencies_path, notice: "Agency deleted successfully."
  end

  def impersonate
    @agency = find_agency_by_obfuscated_id(params[:id])

    owner = @agency.agency_admins.find_by(role: "owner")

    if owner
      sign_in(owner)

      session[:impersonating] = true
      session[:impersonated_agency_id] = @agency.id
      session[:impersonated_agency_name] = @agency.name
      session[:impersonated_user_email] = owner.email

      safe_sub = safe_subdomain(@agency.subdomain)
      if safe_sub
        redirect_to "https://#{safe_sub}.cleanbooking.io/agency/dashboard",
                    notice:
                      "Now impersonating #{@agency.name} as #{owner.email}",
                    allow_other_host: true
      else
        redirect_to admin_agency_path(@agency),
                    alert: "Invalid agency subdomain"
      end
    else
      redirect_to admin_agency_path(@agency),
                  alert: "No owner found for this agency"
    end
  end

  def stop_impersonating
    if session[:impersonating]
      # Clear impersonation session data
      session.delete(:impersonating)
      session.delete(:impersonated_agency_id)
      session.delete(:impersonated_agency_name)
      session.delete(:impersonated_user_email)

      # Sign out the current user
      sign_out(current_agency_admin) if current_agency_admin

      redirect_to admin_agencies_path,
                  notice: "Stopped impersonating. Returned to admin dashboard."
    else
      redirect_to admin_agencies_path, alert: "No active impersonation session."
    end
  end

  def send_password_reset
    @agency = find_agency_by_obfuscated_id(params[:id])

    owner = @agency.agency_admins.find_by(role: "owner")

    if owner
      owner.update!(
        reset_password_token: SecureRandom.hex(20),
        reset_password_sent_at: Time.current
      )

      UserMailer.password_reset(owner).deliver_now

      redirect_to admin_agency_path(@agency),
                  notice: "Password reset email sent to #{@agency.owner_email}"
    else
      redirect_to admin_agency_path(@agency),
                  alert: "No owner found for this agency"
    end
  end

  def change_plan
    @agency = find_agency_by_obfuscated_id(params[:id])
    new_package_id = params[:package_id]

    begin
      new_package = Package.find(new_package_id)

      if @agency.stripe_subscription_id.present?
        # Get the new Stripe price for the package
        stripe_price =
          Stripe::Price
            .list(
              product: new_package.stripe_product_id,
              active: true,
              limit: 1
            )
            .data
            .first

        if stripe_price
          stripe_subscription =
            Stripe::Subscription.retrieve(@agency.stripe_subscription_id)
          Stripe::SubscriptionItem.update(
            stripe_subscription.items.data.first.id,
            { price: stripe_price.id }
          )
          @agency.update!(
            package: new_package,
            subscription_status: stripe_subscription.status
          )

          redirect_to admin_agency_path(@agency),
                      notice: "Plan changed successfully to #{new_package.name}"
        else
          redirect_to admin_agency_path(@agency),
                      alert: "Stripe price not found for the selected package"
        end
      else
        if @agency.stripe_customer_id.blank?
          stripe_customer =
            Stripe::Customer.create(
              email: @agency.owner_email,
              name: @agency.name,
              metadata: {
                agency_id: @agency.id,
                subdomain: @agency.subdomain
              }
            )
          test_payment_method =
            Stripe::PaymentMethod.create(
              type: "card",
              card: {
                token: "tok_visa"
              }
            )
          Stripe::PaymentMethod.attach(
            test_payment_method.id,
            { customer: stripe_customer.id }
          )

          # Set as default payment method
          Stripe::Customer.update(
            stripe_customer.id,
            {
              invoice_settings: {
                default_payment_method: test_payment_method.id
              }
            }
          )

          @agency.update!(stripe_customer_id: stripe_customer.id)
        end

        stripe_price =
          Stripe::Price
            .list(
              product: new_package.stripe_product_id,
              active: true,
              limit: 1
            )
            .data
            .first

        if stripe_price
          stripe_subscription =
            Stripe::Subscription.create(
              customer: @agency.stripe_customer_id,
              items: [ { price: stripe_price.id } ],
              metadata: {
                agency_id: @agency.id,
                package_name: new_package.name
              }
            )

          @agency.update!(
            package: new_package,
            stripe_subscription_id: stripe_subscription.id,
            subscription_status: stripe_subscription.status
          )

          redirect_to admin_agency_path(@agency),
                      notice: "Plan changed successfully to #{new_package.name}"
        else
          redirect_to admin_agency_path(@agency),
                      alert: "Stripe price not found for the selected package"
        end
      end
    rescue Stripe::StripeError => e
      Rails.logger.error "Stripe error changing plan: #{e.message}"
      redirect_to admin_agency_path(@agency),
                  alert: "Error changing plan: #{e.message}"
    rescue ActiveRecord::RecordNotFound
      redirect_to admin_agency_path(@agency), alert: "Package not found"
    end
  end

  private

  def agency_params
    params.require(:agency).permit(
      :name,
      :owner_email,
      :subdomain,
      :logo_url,
      :contact_phone,
      :subscription_status,
      :timezone,
      :stripe_customer_id,
      :stripe_subscription_id,
      :package_id
    )
  end

  def find_agency_by_obfuscated_id(id_or_obfuscated_id)
    # Handle obfuscated IDs
    if id_or_obfuscated_id.is_a?(String) && !id_or_obfuscated_id.match?(/^\d+$/)
      # Try to find by obfuscated ID
      decoded_id = IdObfuscator.decode(id_or_obfuscated_id)
      Agency.includes(:package).find(decoded_id)
    else
      # Use regular ID
      Agency.includes(:package).find(id_or_obfuscated_id)
    end
  rescue ArgumentError, ActiveRecord::RecordNotFound
    # Handle invalid obfuscated ID or not found
    raise ActiveRecord::RecordNotFound, "Couldn't find Agency"
  end

  def safe_subdomain(subdomain)
    # Only allow alphanumeric and hyphens, and not empty
    if subdomain.present? && subdomain =~ /\A[a-zA-Z0-9\-]+\z/
      subdomain
    else
      nil
    end
  end
end
