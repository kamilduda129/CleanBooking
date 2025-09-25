module Agency::UsersHelper
  def user_status_badge(user)
    status_class = case user.status
    when "active"
                    "bg-green-100 text-green-800"
    when "inactive"
                    "bg-gray-100 text-gray-800"
    when "suspended"
                    "bg-red-100 text-red-800"
    else
                    "bg-gray-100 text-gray-800"
    end

    content_tag :span, user.status&.titleize, class: "inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium #{status_class}"
  end

  def user_role_badge(role_name)
    content_tag :span, role_name, class: "inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-purple-100 text-purple-800"
  end

  def user_avatar(user)
    if user.respond_to?(:avatar_url) && user.avatar_url.present?
      image_tag user.avatar_url, class: "w-10 h-10 rounded-full object-cover", alt: "Profile photo"
    else
      content_tag :div, class: "w-10 h-10 bg-purple-100 rounded-full flex items-center justify-center" do
        content_tag :span, user.name&.first&.upcase, class: "text-sm font-medium text-purple-600"
      end
    end
  end

  def user_id_display(user)
    "U-#{user.id.to_s.rjust(4, '0')}"
  end

  def user_last_login_display(user)
    # Check if the user responds to last_sign_in_at (Devise attribute)
    if user.respond_to?(:last_sign_in_at) && user.last_sign_in_at.present?
      user.last_sign_in_at.strftime("%Y-%m-%d %I:%M %p")
    else
      "Never"
    end
  end

  def user_join_date_display(user)
    user.created_at.strftime("%Y-%m-%d")
  end

  def user_roles_display(user)
    if user.role.present?
      user_role_badge(user.role).html_safe
    else
      content_tag :span, "No role assigned", class: "text-gray-500 text-sm"
    end
  end
end
