module Agency::GiftCardsHelper
  def gift_card_status_badge_class(status)
    case status
    when "active"
      "bg-green-100 text-green-800"
    when "redeemed"
      "bg-purple-100 text-purple-800"
    when "expired"
      "bg-orange-100 text-orange-800"
    else
      "bg-gray-100 text-gray-800"
    end
  end

  def gift_card_status_icon(status)
    case status
    when "active"
      "gift"
    when "redeemed"
      "check"
    when "expired"
      "alert-triangle"
    else
      "help-circle"
    end
  end

  def format_gift_card_amount(amount)
    "$#{number_with_precision(amount, precision: 2)}"
  end

  def format_gift_card_balance(balance)
    "$#{number_with_precision(balance, precision: 2)}"
  end

  def days_until_expiry(expires_at)
    return 0 if expires_at < Time.current
    ((expires_at - Time.current) / 1.day).to_i
  end

  def gift_card_expiry_status(expires_at)
    days = days_until_expiry(expires_at)
    if days > 30
      { text: "in #{days} days", class: "text-green-600" }
    elsif days > 7
      { text: "in #{days} days", class: "text-orange-600" }
    elsif days > 0
      { text: "in #{days} days", class: "text-red-600" }
    elsif days == 0
      { text: "Today", class: "text-orange-600" }
    else
      { text: "Expired", class: "text-red-600" }
    end
  end
end
