class Agency::DashboardController < ApplicationController
  layout "agency"
  before_action :set_agency

  def index
    @total_bookings = @agency.bookings.count
    @active_customers = @agency.customers.count

    @featured_upcoming_booking = @agency.bookings
      .where("scheduled_date >= ?", Date.current)
      .order(scheduled_date: :asc, scheduled_hour: :asc, scheduled_minute: :asc)
      .first

    @upcoming_bookings = @agency.bookings
      .where("scheduled_date >= ?", Date.current)
      .where.not(id: @featured_upcoming_booking&.id)
      .order(scheduled_date: :asc, scheduled_hour: :asc, scheduled_minute: :asc)
      .limit(5)

    @recent_customers = @agency.customers.order(created_at: :desc).limit(3)
    @revenue = @agency.bookings.sum(:total_price)
    @avg_booking_value = @agency.bookings.average(:total_price).to_f.round(2)

    # bookings_change
    now = Time.zone.now
    last_7 = @agency.bookings.where(created_at: (now - 7.days)..now).count
    prev_7 = @agency.bookings.where(created_at: (now - 14.days)...(now - 7.days)).count
    if prev_7 > 0
      @bookings_change = (((last_7 - prev_7).to_f / prev_7) * 100).round(1)
    else
      @bookings_change = last_7 > 0 ? 100.0 : 0.0
    end

    # customers_change
    last_7_cust = @agency.customers.where(created_at: (now - 7.days)..now).count
    prev_7_cust = @agency.customers.where(created_at: (now - 14.days)...(now - 7.days)).count
    if prev_7_cust > 0
      @customers_change = (((last_7_cust - prev_7_cust).to_f / prev_7_cust) * 100).round(1)
    else
      @customers_change = last_7_cust > 0 ? 100.0 : 0.0
    end

    # revenue_change
    last_7_revenue = @agency.bookings.where(created_at: (now - 7.days)..now).sum(:total_price)
    prev_7_revenue = @agency.bookings.where(created_at: (now - 14.days)...(now - 7.days)).sum(:total_price)
    if prev_7_revenue > 0
      @revenue_change = (((last_7_revenue - prev_7_revenue).to_f / prev_7_revenue) * 100).round(1)
    else
      @revenue_change = last_7_revenue > 0 ? 100.0 : 0.0
    end

    # avg_booking_value_change
    last_7_avg = @agency.bookings.where(created_at: (now - 7.days)..now).average(:total_price).to_f
    prev_7_avg = @agency.bookings.where(created_at: (now - 14.days)...(now - 7.days)).average(:total_price).to_f
    if prev_7_avg > 0
      @avg_booking_value_change = (((last_7_avg - prev_7_avg) / prev_7_avg) * 100).round(1)
    else
      @avg_booking_value_change = last_7_avg > 0 ? 100.0 : 0.0
    end

    # Get date range from params or default to 30 days
    @selected_date_range = params[:date_range] || "30_days"
    @selected_booking_date_range = params[:booking_date_range] || "30_days"
    @selected_sales_date_range = params[:sales_date_range] || "30_days"

    # Customer Insights Data
    calculate_customer_insights(@selected_date_range)

    # Booking Analytics Data
    calculate_booking_analytics(@selected_booking_date_range)

    # Sales Performance Data
    calculate_sales_performance(@selected_sales_date_range)
  end

  private

  def calculate_customer_insights(date_range = "30_days")
    now = Time.zone.now
    start_date = get_start_date(date_range)
    previous_start_date = get_previous_start_date(date_range)

    # Total customers
    @total_customers = @agency.customers.count

    # Customer growth calculation
    customers_current_period = @agency.customers.where(created_at: start_date..now).count
    customers_previous_period = @agency.customers.where(created_at: previous_start_date...start_date).count
    if customers_previous_period > 0
      @customer_growth_percentage = (((customers_current_period - customers_previous_period).to_f / customers_previous_period) * 100).round(1)
    else
      @customer_growth_percentage = customers_current_period > 0 ? 100.0 : 0.0
    end

    # Customer categories based on date range
    @qualified_leads = Customer.qualified_leads(@agency, start_date)
    @recurring_customers = Customer.recurring_customers(@agency, start_date)
    @first_time_clients = Customer.first_time_clients(@agency, start_date)
    @churned_customers = Customer.churned_customers(@agency, start_date)

    # Customer composition percentages
    total_with_bookings = @qualified_leads
    if total_with_bookings > 0
      @recurring_percentage = ((@recurring_customers.to_f / total_with_bookings) * 100).round(1)
      @new_percentage = ((@first_time_clients.to_f / total_with_bookings) * 100).round(1)
      @churned_percentage = ((@churned_customers.to_f / total_with_bookings) * 100).round(1)
    else
      @recurring_percentage = 0
      @new_percentage = 0
      @churned_percentage = 0
    end

    # Retention and churn rates
    total_customers_with_bookings = @agency.customers.joins(:bookings).distinct.count
    if total_customers_with_bookings > 0
      @retention_rate = ((@recurring_customers.to_f / total_customers_with_bookings) * 100).round(1)
      @churn_rate = ((@churned_customers.to_f / total_customers_with_bookings) * 100).round(1)
    else
      @retention_rate = 0
      @churn_rate = 0
    end

    # Growth percentages for individual metrics
    calculate_growth_metrics(now, start_date, previous_start_date)
  end

  def calculate_growth_metrics(now, start_date, previous_start_date)
    # Qualified leads growth
    qualified_current = @agency.customers.joins(:bookings).where(created_at: start_date..now).distinct.count
    qualified_previous = @agency.customers.joins(:bookings).where(created_at: previous_start_date...start_date).distinct.count
    @qualified_leads_growth = calculate_growth_percentage(qualified_current, qualified_previous)

    # Recurring customers growth
    recurring_current = @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) > 1").where(created_at: start_date..now).count.count
    recurring_previous = @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) > 1").where(created_at: previous_start_date...start_date).count.count
    @recurring_customers_growth = calculate_growth_percentage(recurring_current, recurring_previous)

    # First-time clients growth
    first_time_current = @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) = 1").where(created_at: start_date..now).count.count
    first_time_previous = @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) = 1").where(created_at: previous_start_date...start_date).count.count
    @first_time_clients_growth = calculate_growth_percentage(first_time_current, first_time_previous)

    # Churned customers growth
    churned_current = @agency.customers.joins(:bookings).where("bookings.scheduled_date < ?", now - 90.days).where(created_at: start_date..now).distinct.count
    churned_previous = @agency.customers.joins(:bookings).where("bookings.scheduled_date < ?", now - 90.days).where(created_at: previous_start_date...start_date).distinct.count
    @churned_customers_growth = calculate_growth_percentage(churned_current, churned_previous)
  end

  def calculate_growth_percentage(current, previous)
    if previous > 0
      (((current - previous).to_f / previous) * 100).round(1)
    else
      current > 0 ? 100.0 : 0.0
    end
  end

  def get_start_date(date_range)
    now = Time.zone.now
    case date_range
    when "7_days"
      now - 7.days
    when "30_days"
      now - 30.days
    when "90_days"
      now - 90.days
    when "year_to_date"
      now.beginning_of_year
    else
      now - 30.days
    end
  end

  def get_previous_start_date(date_range)
    start_date = get_start_date(date_range)
    case date_range
    when "7_days"
      start_date - 7.days
    when "30_days"
      start_date - 30.days
    when "90_days"
      start_date - 90.days
    when "year_to_date"
      start_date - 1.year
    else
      start_date - 30.days
    end
  end

  def calculate_booking_analytics(date_range = "30_days")
    now = Time.zone.now
    start_date = get_start_date(date_range)
    previous_start_date = get_previous_start_date(date_range)

    # Total bookings for the period
    @total_bookings = @agency.bookings.where(created_at: start_date..now).count

    # Quote to booking rate
    total_quotes = @agency.bookings.where(status: "quote", created_at: start_date..now).count
    total_bookings_from_quotes = @agency.bookings.where(status: "completed", created_at: start_date..now).count
    @quote_to_booking_rate = total_quotes > 0 ? ((total_bookings_from_quotes.to_f / total_quotes) * 100).round(1) : 0

    # Recurring bookings (bookings from customers with multiple bookings)
    recurring_customer_ids = @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) > 1").pluck(:id)
    @recurring_bookings = @agency.bookings.where(customer_id: recurring_customer_ids, created_at: start_date..now).count

    # One-time bookings (bookings from customers with single booking)
    one_time_customer_ids = @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) = 1").pluck(:id)
    @one_time_bookings = @agency.bookings.where(customer_id: one_time_customer_ids, created_at: start_date..now).count

    # Recurring percentage for progress bar
    total_bookings_in_period = @recurring_bookings + @one_time_bookings
    @recurring_percentage = total_bookings_in_period > 0 ? ((@recurring_bookings.to_f / total_bookings_in_period) * 100).round(1) : 0

    # Completion rate
    completed_bookings = @agency.bookings.where(status: "completed", created_at: start_date..now).count
    @completion_rate = @total_bookings > 0 ? ((completed_bookings.to_f / @total_bookings) * 100).round(1) : 0

    # Growth calculations
    calculate_booking_growth_metrics(now, start_date, previous_start_date)

    # Booking trend data for chart
    trend_data = generate_booking_trend_data(date_range)
    @booking_trend_data = trend_data[:data]
    @booking_trend_labels = trend_data[:labels]
  end

  def calculate_booking_growth_metrics(now, start_date, previous_start_date)
    # Total bookings growth
    bookings_current = @agency.bookings.where(created_at: start_date..now).count
    bookings_previous = @agency.bookings.where(created_at: previous_start_date...start_date).count
    @bookings_change = calculate_growth_percentage(bookings_current, bookings_previous)

    # Quote to booking rate growth
    quotes_current = @agency.bookings.where(status: "quote", created_at: start_date..now).count
    quotes_previous = @agency.bookings.where(status: "quote", created_at: previous_start_date...start_date).count
    completed_current = @agency.bookings.where(status: "completed", created_at: start_date..now).count
    completed_previous = @agency.bookings.where(status: "completed", created_at: previous_start_date...start_date).count

    rate_current = quotes_current > 0 ? (completed_current.to_f / quotes_current * 100) : 0
    rate_previous = quotes_previous > 0 ? (completed_previous.to_f / quotes_previous * 100) : 0
    @quote_to_booking_rate_change = calculate_growth_percentage(rate_current, rate_previous)

    # Recurring bookings growth
    recurring_current = @agency.bookings.joins(:customer).where(customers: { id: @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) > 1").pluck(:id) }, created_at: start_date..now).count
    recurring_previous = @agency.bookings.joins(:customer).where(customers: { id: @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) > 1").pluck(:id) }, created_at: previous_start_date...start_date).count
    @recurring_bookings_change = calculate_growth_percentage(recurring_current, recurring_previous)

    # One-time bookings growth
    one_time_current = @agency.bookings.joins(:customer).where(customers: { id: @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) = 1").pluck(:id) }, created_at: start_date..now).count
    one_time_previous = @agency.bookings.joins(:customer).where(customers: { id: @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) = 1").pluck(:id) }, created_at: previous_start_date...start_date).count
    @one_time_bookings_change = calculate_growth_percentage(one_time_current, one_time_previous)
  end

  def generate_booking_trend_data(date_range)
    now = Time.zone.now
    start_date = get_start_date(date_range)

    case date_range
    when "7_days"
      # Daily data for 7 days
      data = (0..6).map do |i|
        date = now - i.days
        @agency.bookings.where(created_at: date.beginning_of_day..date.end_of_day).count
      end.reverse
      labels = (0..6).map { |i| (now - i.days).strftime("%b %d") }.reverse
      { data: data, labels: labels }
    when "30_days"
      # Weekly data for 30 days (4 weeks)
      data = (0..3).map do |i|
        week_start = now - (3-i).weeks
        week_end = week_start + 6.days
        @agency.bookings.where(created_at: week_start..week_end).count
      end
      labels = (0..3).map { |i| "Week #{i+1}" }
      { data: data, labels: labels }
    when "90_days"
      # Monthly data for 90 days (3 months)
      data = (0..2).map do |i|
        month_start = now - (2-i).months
        month_end = month_start.end_of_month
        @agency.bookings.where(created_at: month_start..month_end).count
      end
      labels = (0..2).map { |i| (now - (2-i).months).strftime("%b") }
      { data: data, labels: labels }
    when "year_to_date"
      # Quarterly data for year to date
      quarters = []
      labels = []
      current_quarter = now.beginning_of_year
      quarter_count = 1
      while current_quarter <= now
        quarter_end = [ current_quarter.end_of_quarter, now ].min
        quarters << @agency.bookings.where(created_at: current_quarter..quarter_end).count
        labels << "Q#{quarter_count}"
        current_quarter = current_quarter + 3.months
        quarter_count += 1
      end
      { data: quarters, labels: labels }
    else
      # Default to weekly data
      data = (0..3).map do |i|
        week_start = now - (3-i).weeks
        week_end = week_start + 6.days
        @agency.bookings.where(created_at: week_start..week_end).count
      end
      labels = (0..3).map { |i| "Week #{i+1}" }
      { data: data, labels: labels }
    end
  end

  def calculate_sales_performance(date_range = "30_days")
    now = Time.zone.now
    start_date = get_start_date(date_range)
    previous_start_date = get_previous_start_date(date_range)

    # Monthly Revenue (total revenue for the current period)
    @monthly_revenue = @agency.bookings.where(created_at: start_date..now).sum(:total_price)

    # MRR (Monthly Recurring Revenue) - revenue from recurring customers
    recurring_customer_ids = @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) > 1").pluck(:id)
    @mrr = @agency.bookings.where(customer_id: recurring_customer_ids, created_at: start_date..now).sum(:total_price)

    # One-time sales (revenue from one-time customers)
    one_time_customer_ids = @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) = 1").pluck(:id)
    @one_time_sales = @agency.bookings.where(customer_id: one_time_customer_ids, created_at: start_date..now).sum(:total_price)

    # Recurring percentage for sales
    total_revenue = @mrr + @one_time_sales
    @recurring_percentage_sales = total_revenue > 0 ? ((@mrr.to_f / total_revenue) * 100).round(1) : 0

    # Average MRR per customer
    recurring_customers_count = recurring_customer_ids.count
    @avg_mrr_per_customer = recurring_customers_count > 0 ? (@mrr.to_f / recurring_customers_count).round(2) : 0

    # MRR Churn Rate (customers who haven't booked in 90 days)
    churned_customers = @agency.customers.joins(:bookings).where("bookings.scheduled_date < ?", now - 90.days).distinct.count
    total_customers_with_bookings = @agency.customers.joins(:bookings).distinct.count
    @mrr_churn_rate = total_customers_with_bookings > 0 ? ((churned_customers.to_f / total_customers_with_bookings) * 100).round(1) : 0

    # Growth calculations
    calculate_sales_growth_metrics(now, start_date, previous_start_date)

    # MRR trend data for chart
    trend_data = generate_mrr_trend_data(date_range)
    @mrr_trend_data = trend_data[:data]
    @mrr_trend_labels = trend_data[:labels]
  end

  def calculate_sales_growth_metrics(now, start_date, previous_start_date)
    # Sales growth percentage
    revenue_current = @agency.bookings.where(created_at: start_date..now).sum(:total_price)
    revenue_previous = @agency.bookings.where(created_at: previous_start_date...start_date).sum(:total_price)
    @sales_growth_percentage = calculate_growth_percentage(revenue_current, revenue_previous)

    # MRR growth percentage
    recurring_current_ids = @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) > 1").pluck(:id)
    recurring_previous_ids = @agency.customers.joins(:bookings).where(created_at: previous_start_date...start_date).group("customers.id").having("COUNT(bookings.id) > 1").pluck(:id)

    mrr_current = @agency.bookings.where(customer_id: recurring_current_ids, created_at: start_date..now).sum(:total_price)
    mrr_previous = @agency.bookings.where(customer_id: recurring_previous_ids, created_at: previous_start_date...start_date).sum(:total_price)
    @mrr_growth_percentage = calculate_growth_percentage(mrr_current, mrr_previous)

    # One-time sales change
    one_time_current_ids = @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) = 1").pluck(:id)
    one_time_previous_ids = @agency.customers.joins(:bookings).where(created_at: previous_start_date...start_date).group("customers.id").having("COUNT(bookings.id) = 1").pluck(:id)

    one_time_current = @agency.bookings.where(customer_id: one_time_current_ids, created_at: start_date..now).sum(:total_price)
    one_time_previous = @agency.bookings.where(customer_id: one_time_previous_ids, created_at: previous_start_date...start_date).sum(:total_price)
    @one_time_sales_change = calculate_growth_percentage(one_time_current, one_time_previous)
  end

  def generate_mrr_trend_data(date_range)
    now = Time.zone.now
    start_date = get_start_date(date_range)

    case date_range
    when "7_days"
      # Daily data for 7 days
      data = (0..6).map do |i|
        date = now - i.days
        recurring_ids = @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) > 1").pluck(:id)
        @agency.bookings.where(customer_id: recurring_ids, created_at: date.beginning_of_day..date.end_of_day).sum(:total_price)
      end.reverse
      labels = (0..6).map { |i| (now - i.days).strftime("%b %d") }.reverse
      { data: data, labels: labels }
    when "30_days"
      # Weekly data for 30 days (4 weeks)
      data = (0..3).map do |i|
        week_start = now - (3-i).weeks
        week_end = week_start + 6.days
        recurring_ids = @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) > 1").pluck(:id)
        @agency.bookings.where(customer_id: recurring_ids, created_at: week_start..week_end).sum(:total_price)
      end
      labels = (0..3).map { |i| "Week #{i+1}" }
      { data: data, labels: labels }
    when "90_days"
      # Monthly data for 90 days (3 months)
      data = (0..2).map do |i|
        month_start = now - (2-i).months
        month_end = month_start.end_of_month
        recurring_ids = @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) > 1").pluck(:id)
        @agency.bookings.where(customer_id: recurring_ids, created_at: month_start..month_end).sum(:total_price)
      end
      labels = (0..2).map { |i| (now - (2-i).months).strftime("%b") }
      { data: data, labels: labels }
    when "year_to_date"
      # Quarterly data for year to date
      quarters = []
      labels = []
      current_quarter = now.beginning_of_year
      quarter_count = 1
      while current_quarter <= now
        quarter_end = [ current_quarter.end_of_quarter, now ].min
        recurring_ids = @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) > 1").pluck(:id)
        quarters << @agency.bookings.where(customer_id: recurring_ids, created_at: current_quarter..quarter_end).sum(:total_price)
        labels << "Q#{quarter_count}"
        current_quarter = current_quarter + 3.months
        quarter_count += 1
      end
      { data: quarters, labels: labels }
    else
      # Default to weekly data
      data = (0..3).map do |i|
        week_start = now - (3-i).weeks
        week_end = week_start + 6.days
        recurring_ids = @agency.customers.joins(:bookings).group("customers.id").having("COUNT(bookings.id) > 1").pluck(:id)
        @agency.bookings.where(customer_id: recurring_ids, created_at: week_start..week_end).sum(:total_price)
      end
      labels = (0..3).map { |i| "Week #{i+1}" }
      { data: data, labels: labels }
    end
  end

  def set_agency
    @agency = Agency.find_by(subdomain: request.subdomain)
    unless @agency
      redirect_to root_path, alert: "Agency not found for this subdomain." and return
    end
  end
end
