class UserMailer < ApplicationMailer
  def password_reset(user)
    @user = user
    @reset_url = edit_agency_admin_password_url(reset_password_token: @user.reset_password_token)

    mail to: @user.email, subject: "Reset your password"
  end

  def email_verification
    @user = params[:user]
    @signed_id = @user.generate_token_for(:email_verification)

    mail to: @user.email, subject: "Verify your email"
  end
end
