module Admin::DashboardHelper
    def customer_name_for_charge(charge)
        name = charge.billing_details&.name
        return name if name.present?

        if charge.customer.present?
            cache_key = "stripe_customer:#{charge.customer}"
            customer = Rails.cache.fetch(cache_key, expires_in: 12.hours) do
                Stripe::Customer.retrieve(charge.customer)
            end
            return customer.name if customer.name.present?
        end

        charge.receipt_email || "Unknown"
    end

    def customer_email_for_charge(charge)
        email = charge.billing_details&.email
        return email if email.present?

        return charge.receipt_email if charge.receipt_email.present?

        if charge.customer.present?
            cache_key = "stripe_customer:#{charge.customer}"
            customer = Rails.cache.fetch(cache_key, expires_in: 12.hours) do
                Stripe::Customer.retrieve(charge.customer)
            end
            return customer.email if customer.email.present?
        end

        "No email"
    end

    def agency_for_charge(charge)
        email = customer_email_for_charge(charge)
        Agency.find_by(owner_email: email)
    end

    def plan_and_subdomain_for_charge(charge)
        agency = agency_for_charge(charge)
        if agency
          plan = Package.find_by(id: agency.package_id)&.name || "Unknown"
          subdomain = agency.subdomain || "Unknown"
          [ plan, subdomain ]
        else
          [ "Unknown", "Unknown" ]
        end
    end
end
