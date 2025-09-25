class StripeWebhooksController < ApplicationController
    skip_before_action :verify_authenticity_token

     def receive
        payload = request.body.read
        sig_header = request.env["HTTP_STRIPE_SIGNATURE"]
        endpoint_secret = ENV["STRIPE_WEBHOOK_SECRET"]

        begin
            event = Stripe::Webhook.construct_event(payload, sig_header, endpoint_secret)
        rescue JSON::ParserError
            render status: 400, json: { error: "Invaild payload" }
            return
        rescue Stripe::SignatureVerificationError
            render status: 400, json: { error: "Invaild signature" }
            return
        end

        case event.type
        when "checkout.session.completed"
                handle_checkout_session_completed(event.data.object)
        when "customer.subscription.created"
                handle_subscription_created(event.data.object)
        when "invoice.payment_succeeded"
                handle_invoice_payment_succeeded(event.data.object)
        when "invoice.payment_failed"
                handle_invoice_payment_failed(event.data.object)
        end

        render json: { message: "success" }
    end

    private
    def handle_checkout_session_completed(session)
        agency = Agency.find_by(owner_email: session.customer_email)
        return unless agency

        if agency.stripe_customer_id.blank?
            agency.update!(
                stripe_customer_id: session.customer,
                subscription_status: "active"
            )
        end
    end

    def handle_subscription_created(subscription)
        agency = Agency.find_by(stripe_customer_id: subscription.customer)
        agency&.update(subscription_status: "active", stripe_subscription_id: subscription.id)
    end

    def handle_invoice_payment_succeeded(invoice)
        agency = Agency.find_by(stripe_customer_id: invoice.customer)
        agency&.update(subscription_status: "active")
    end

    def handle_invoice_payment_failed(invoice)
        agency = Agency.find_by(stripe_customer_id: invoice.customer)
        agency&.update(subscription_status: "past_due")
    end
end
