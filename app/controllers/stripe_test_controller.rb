class StripeTestController < ApplicationController
    def checkout
        test_email = "agency0_owner@example.com"
        test_price_id = Package.first&.stripe_price_id_annual
        agency = Agency.find_by(owner_email: test_email)

        session_options = {
            payment_method_types: [ "card" ],
            line_items: [ {
                price: test_price_id,
                quantity: 1
            } ],
            mode: "subscription",
            success_url: "http://localhost:3000/stripe_success?session_id={CHECKOUT_SESSION_ID}",
            cancel_url: "http://localhost:3000/stripe_cancel"
        }

        if agency&.stripe_customer_id.present?
            session_options[:customer] = agency.stripe_customer_id
        else
            session_options[:customer_email] = test_email
        end

        session = Stripe::Checkout::Session.create(session_options)

        redirect_to session.url, allow_other_host: true
    end

    def success
        render plain: "Payment Success!"
    end

    def cancel
        render plain: "Payment Was Cancelled."
    end
end
