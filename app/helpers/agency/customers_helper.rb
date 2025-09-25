module Agency::CustomersHelper
  def customer_status_badge(customer)
    if customer.active?
      content_tag :span, "Active", class: "inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-green-100 text-green-800"
    else
      content_tag :span, "Inactive", class: "inline-flex items-center px-2.5 py-0.5 rounded-full text-xs font-medium bg-red-100 text-red-800"
    end
  end

  def customer_avatar(customer)
    if customer.avatar_url.present?
      image_tag customer.avatar_url, class: "w-10 h-10 rounded-full"
    else
      content_tag :div, class: "w-10 h-10 rounded-full bg-blue-100 flex items-center justify-center" do
        content_tag :span, customer.first_name&.first&.upcase || "C", class: "text-blue-600 font-medium text-sm"
      end
    end
  end

  def customer_id_display(customer)
    "C-#{customer.id.to_s.rjust(4, '0')}"
  end

  def total_spent_display(customer)
    total = customer.bookings.sum(:total_price)
    number_to_currency(total)
  end

  def bookings_count_display(customer)
    customer.bookings.count
  end
end
