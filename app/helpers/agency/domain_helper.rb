module Agency::DomainHelper
  def api_key_status_badge_class(status)
    case status
    when "live"
      "bg-green-100 text-green-800"
    when "test"
      "bg-yellow-100 text-yellow-800"
    when "webhook"
      "bg-purple-100 text-purple-800"
    else
      "bg-gray-100 text-gray-800"
    end
  end



  def format_timestamp(timestamp)
    return "Never" unless timestamp
    timestamp.strftime("%b %d, %Y, %I:%M %p")
  end

  def api_key_type_icon(key_type)
    case key_type
    when "production"
      '<i data-lucide="key" class="w-4 h-4"></i>'.html_safe
    when "test"
      '<i data-lucide="key" class="w-4 h-4"></i>'.html_safe
    when "webhook"
      '<i data-lucide="key" class="w-4 h-4"></i>'.html_safe
    else
      '<i data-lucide="key" class="w-4 h-4"></i>'.html_safe
    end
  end
end
