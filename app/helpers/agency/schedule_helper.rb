module Agency::ScheduleHelper
  # Helper methods for schedule views
  def format_booking_time(booking)
    return "No time set" unless booking.scheduled_hour.present? && booking.scheduled_minute.present?

    hour = booking.scheduled_hour.to_i
    minute = booking.scheduled_minute.to_i
    period = booking.scheduled_period || (hour >= 12 ? "PM" : "AM")

    # Convert to 12-hour format
    display_hour = hour == 0 ? 12 : hour > 12 ? hour - 12 : hour
    "#{display_hour}:#{minute.to_s.rjust(2, '0')} #{period}"
  end

  def format_booking_duration(booking)
    return "2 hours" unless booking.duration_option.present?
    "#{booking.duration_option} hours"
  end

  def get_calendar_view_type(filter)
    case filter
    when "day"
      "timeGridDay"
    when "week"
      "timeGridWeek"
    when "month"
      "dayGridMonth"
    else
      "timeGridDay"
    end
  end

  def schedule_path_for(view: nil, filter: nil, date: nil)
    if filter == "day" && date.present?
      agency_schedule_view_filter_date_path(view: view, filter: filter, date: date)
    elsif view && filter
      agency_schedule_view_filter_path(view: view, filter: filter)
    elsif view
      agency_schedule_view_path(view: view)
    else
      agency_schedule_path
    end
  end

  def schedule_navigation_path(direction, current_view, current_filter, current_date)
    new_date = case direction
    when :prev
                 current_date - 1.day
    when :next
                 current_date + 1.day
    else
                 current_date
    end

    schedule_path_for(
      view: current_view,
      filter: current_filter,
      date: new_date.strftime("%Y-%m-%d")
    )
  end
end
