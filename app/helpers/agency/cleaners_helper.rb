module Agency::CleanersHelper
  def cleaner_status_badge(status)
    case status
    when "active"
      content_tag :span, "Active", class: "inline-flex px-2 py-1 text-xs font-semibold rounded-full bg-green-100 text-green-800"
    when "inactive"
      content_tag :span, "Inactive", class: "inline-flex px-2 py-1 text-xs font-semibold rounded-full bg-red-100 text-red-800"
    else
      content_tag :span, status&.titleize, class: "inline-flex px-2 py-1 text-xs font-semibold rounded-full bg-gray-100 text-gray-800"
    end
  end

  def cleaner_avatar(cleaner, size: "h-10 w-10")
    if cleaner.avatar_url.present?
      image_tag cleaner.avatar_url, alt: cleaner.name, class: "#{size} rounded-full object-cover mx-auto"
    else
      content_tag :div, class: "#{size} rounded-full bg-blue-100 flex items-center justify-center mx-auto" do
        content_tag :span, cleaner.initials, class: "text-sm font-medium text-blue-600"
      end
    end
  end

  def cleaner_rating_display(rating = nil)
    rating ||= rand(4.0..5.0).round(1)
    content_tag :div, class: "text-center" do
      concat content_tag(:span, rating, class: "font-medium")
      #   concat content_tag(:svg, '', class: 'w-4 h-4 ml-1 text-yellow-400', fill: 'currentColor', viewBox: '0 0 20 20') do
      #     content_tag :path, '', d: 'M9.049 2.927c.3-.921 1.603-.921 1.902 0l1.07 3.292a1 1 0 00.95.69h3.462c.969 0 1.371 1.24.588 1.81l-2.8 2.034a1 1 0 00-.364 1.118l1.07 3.292c.3.921-.755 1.688-1.54 1.118l-2.8-2.034a1 1 0 00-1.175 0l-2.8 2.034c-.784.57-1.838-.197-1.539-1.118l1.07-3.292a1 1 0 00-.364-1.118L2.98 8.72c-.783-.57-.38-1.81.588-1.81h3.461a1 1 0 00.951-.69l1.07-3.292z'
      #   end
    end.html_safe
  end
end
