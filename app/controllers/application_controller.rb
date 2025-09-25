class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  set_current_tenant_through_filter

  allow_browser versions: :modern

  # before_action :set_current_request_details
  # before_action :authenticate

  before_action :find_agency_by_subdomain


  private
    # def authenticate
    #   if session_record = Session.find_by_id(cookies.signed[:session_token])
    #     Current.session = session_record
    #   else
    #     redirect_to sign_in_path
    #   end

    # def set_current_request_details
    #   Current.user_agent = request.user_agent
    #   Current.ip_address = request.ip
    # end

    def find_agency_by_subdomain
      if request.subdomain.present? && request.subdomain != "www"
        agency = Agency.find_by(subdomain: request.subdomain)
        set_current_tenant(@agency)
      end
    end
end
