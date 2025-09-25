class Agency::ScheduleController < ApplicationController
  layout "agency"

  def index
    @view = params[:view] || "normal"
    @filter = params[:filter] || "day"

    if params[:date].present?
      @selected_date = Date.parse(params[:date])
    elsif @filter == "day"
      @selected_date = Date.current
    else
      @selected_date = Date.current
    end

    # Find the agency first
    @agency = Agency.find_by(subdomain: request.subdomain)

    if @agency.nil?
      @todays_bookings = Booking.none.page(params[:page]).per(5)
      @cleaners = []
      return
    end

    # Fetch cleaners for resource view
    @cleaners = @agency.cleaners.order(:first_name, :last_name)
    if @cleaners.empty?
      # Create some sample cleaners if none exist (for demo purposes)
      @cleaners = [
        OpenStruct.new(id: 1, first_name: "Angel", last_name: "S.", display_name: "Angel S."),
        OpenStruct.new(id: 2, first_name: "Audrey", last_name: "D.", display_name: "Audrey D."),
        OpenStruct.new(id: 3, first_name: "Kiana", last_name: "A.", display_name: "Kiana A."),
        OpenStruct.new(id: 4, first_name: "Mattie", last_name: "H.", display_name: "Mattie H.")
      ]
    end

    begin
      case @filter
      when "day"
        @all_bookings = @agency.bookings
          .includes(:customer, :service, :cleaner)
          .where(scheduled_date: @selected_date)
          .order(:scheduled_hour, :scheduled_minute)
        @todays_bookings = @all_bookings.page(params[:page]).per(5)
      when "week"
        start_of_week = @selected_date.beginning_of_week(:monday)
        end_of_week = @selected_date.end_of_week(:monday)
        @all_bookings = @agency.bookings
          .includes(:customer, :service, :cleaner)
          .where(scheduled_date: start_of_week..end_of_week)
          .order(:scheduled_date, :scheduled_hour, :scheduled_minute)
        @todays_bookings = @all_bookings.page(params[:page]).per(5)
      when "month"
        start_of_month = @selected_date.beginning_of_month
        end_of_month = @selected_date.end_of_month
        @all_bookings = @agency.bookings
          .includes(:customer, :service, :cleaner)
          .where(scheduled_date: start_of_month..end_of_month)
          .order(:scheduled_date, :scheduled_hour, :scheduled_minute)
        @todays_bookings = @all_bookings.page(params[:page]).per(5)
      else
        @all_bookings = @agency.bookings
          .includes(:customer, :service, :cleaner)
          .where(scheduled_date: @selected_date)
          .order(:scheduled_hour, :scheduled_minute)
        @todays_bookings = @all_bookings.page(params[:page]).per(5)
      end

      unless @todays_bookings.respond_to?(:current_page)
        @todays_bookings = Booking.none.page(params[:page]).per(5)
        @all_bookings = Booking.none
      end

    rescue => e
      Rails.logger.error "Error in schedule controller: #{e.message}"
      @todays_bookings = Booking.none.page(params[:page]).per(5)
    end
  end

  def events
    @agency = Agency.find_by(subdomain: request.subdomain)

    if @agency.nil?
      render json: []
      return
    end

    start_date = params[:start] ? Date.parse(params[:start]) : Date.current
    end_date = params[:end] ? Date.parse(params[:end]) : Date.current

    bookings = @agency.bookings
      .includes(:customer, :service, :cleaner)
      .where(scheduled_date: start_date..end_date)
      .order(:scheduled_date, :scheduled_hour, :scheduled_minute)

    Rails.logger.info "Date range: #{start_date} to #{end_date}"
    Rails.logger.info "Total bookings in date range: #{bookings.count}"
    Rails.logger.info "Sample booking dates: #{bookings.pluck(:scheduled_date).first(5)}"

    events = bookings.map do |booking|
      Rails.logger.info "Processing booking #{booking.id}: date=#{booking.scheduled_date}, hour=#{booking.scheduled_hour}, minute=#{booking.scheduled_minute}"

      if booking.scheduled_hour.present? && booking.scheduled_minute.present? && booking.scheduled_date.present?
        begin
          start_time = Time.parse("#{booking.scheduled_date} #{booking.scheduled_hour}:#{booking.scheduled_minute}")
          end_time = booking.duration_option.present? ? start_time + booking.duration_option.to_i.hours : start_time + 2.hours

          event = {
            id: booking.id,
            title: "#{booking.service&.name || 'Booking'} - #{booking.customer&.display_name}",
            start: start_time.iso8601,
            end: end_time.iso8601,
            backgroundColor: "#3b82f6",
            borderColor: "#1d4ed8",
            textColor: "#ffffff",
            extendedProps: {
              customer: booking.customer&.display_name,
              service: booking.service&.name,
              address: [ booking.where_address, booking.where_city, booking.where_state, booking.where_zip ].compact.join(", "),
              cleaner: booking.cleaner&.display_name,
              cleaner_id: booking.cleaner_id,
              duration: booking.duration_option
            }
          }

          Rails.logger.info "Created event: #{event[:title]} at #{event[:start]}"
          event
        rescue => e
          Rails.logger.error "Error creating event for booking #{booking.id}: #{e.message}"
          nil
        end
      else
        Rails.logger.info "Skipping booking #{booking.id} - missing time data"
        nil
      end
    end.compact

    Rails.logger.info "Total events: #{events.count}"
    Rails.logger.info "Events: #{events.inspect}"

    # Add debug logging for the request
    Rails.logger.info "Events request - start_date: #{start_date}, end_date: #{end_date}"
    Rails.logger.info "Bookings found: #{bookings.count}"

    render json: events
  end
end
