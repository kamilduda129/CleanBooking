module Agency::DiscountsHelper
  def discount_status_badge_class(status)
    case status
    when "active"
      "bg-green-100 text-green-800"
    when "expired"
      "bg-red-100 text-red-800"
    when "scheduled"
      "bg-blue-100 text-blue-800"
    when "inactive"
      "bg-gray-100 text-gray-800"
    else
      "bg-gray-100 text-gray-800"
    end
  end

  def discount_status_icon(status)
    case status
    when "active"
      '<i data-lucide="circle-check-big" class="w-4 h-4 mr-1"></i>'.html_safe
    when "expired"
      '<svg class="w-3 h-3 mr-1" fill="currentColor" viewBox="0 0 20 20">
        <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zM8.707 7.293a1 1 0 00-1.414 1.414L8.586 10l-1.293 1.293a1 1 0 101.414 1.414L10 11.414l1.293 1.293a1 1 0 001.414-1.414L11.414 10l1.293-1.293a1 1 0 00-1.414-1.414L10 8.586 8.707 7.293z" clip-rule="evenodd"></path>
      </svg>'.html_safe
    when "scheduled"
      '<svg class="w-3 h-3 mr-1" fill="currentColor" viewBox="0 0 20 20">
        <path fill-rule="evenodd" d="M10 18a8 8 0 100-16 8 8 0 000 16zm1-12a1 1 0 10-2 0v4a1 1 0 00.293.707l2.828 2.829a1 1 0 101.415-1.415L11 9.586V6z" clip-rule="evenodd"></path>
      </svg>'.html_safe
    else
      ""
    end
  end

  def format_discount_value(discount)
    if discount.percentage?
      "#{discount.discount_value}% off"
    else
      "$#{number_with_precision(discount.discount_value, precision: 2)} off"
    end
  end

  def format_minimum_purchase(discount)
    if discount.minimum_purchase_amount.present? && discount.minimum_purchase_amount > 0
      "$#{number_with_precision(discount.minimum_purchase_amount, precision: 0)}"
    else
      "No minimum"
    end
  end

  def format_usage_count(discount)
    if discount.total_usage_limit.present?
      "#{discount.usage_count}/#{discount.total_usage_limit} used"
    else
      "#{discount.usage_count}/Unlimited used"
    end
  end

  def days_until_expiry(discount)
    return nil unless discount.expires_at.present?

    days = (discount.expires_at - Time.current).to_i / 1.day
    if days > 0
      "#{days} day#{'s' if days != 1}"
    elsif days == 0
      "Expires today"
    else
      "Expired #{days.abs} day#{'s' if days.abs != 1} ago"
    end
  end

  def days_until_start(discount)
    return nil unless discount.starts_at.present? && discount.starts_at > Time.current

    days = (discount.starts_at - Time.current).to_i / 1.day
    "#{days} day#{'s' if days != 1}"
  end
end
