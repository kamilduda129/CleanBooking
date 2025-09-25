module ApplicationHelper
  def nav_link_to(name, path, icon:)
    active = current_page?(path)
    classes = "flex items-center px-4 py-3 font-medium rounded-xl hover:rounded-xl"
    classes +=
      active ? " bg-blue-50 text-blue-600" : " text-gray-700 hover:bg-gray-100"
    link_to path, class: classes do
      icon.html_safe + name
    end
  end

  def impersonating?
    session[:impersonating] == true
  end

  def impersonated_agency_name
    session[:impersonated_agency_name]
  end

  def impersonated_user_email
    session[:impersonated_user_email]
  end
end
