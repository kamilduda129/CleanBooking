class AdminUserMailer < ApplicationMailer
  default from: "no-reply@cleanbooking.io"

  def invite(user)
    @user = user
    @admin_login_url = "#{root_url}admin"
    mail(to: @user.email, subject: "You are invited to CleanBooking Admin")
  end

  def password_reset(user)
    @user = user
    @admin_login_url = "#{root_url}admin"
    @default_password = "cleanbooking.io"
    mail(to: @user.email, subject: "Your password has been reset - CleanBooking Admin")
  end
end
