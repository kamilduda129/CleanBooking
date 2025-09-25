class StripeAnalyticsService
  def initialize(start_date:, end_date:)
    @start_date = start_date.beginning_of_day.to_i
    @end_date = end_date.end_of_day.to_i
    Stripe.api_key = Rails.application.credentials.dig(:stripe, :secret_key)
  end

  def kpis
    charges = Stripe::Charge.list(
      created: { gte: @start_date, lte: @end_date },
      limit: 100,
      expand: [ "data.refunds" ]
    ).auto_paging_each.to_a

    current = calculate_kpis(charges)

    period_length = @end_date - @start_date + 1
    prev_start = @start_date - period_length
    prev_end = @start_date - 1
    prev_charges = Stripe::Charge.list(
      created: { gte: prev_start, lte: prev_end },
      limit: 100,
      expand: [ "data.refunds" ]
    ).auto_paging_each.to_a
    previous = calculate_kpis(prev_charges)

    {
      gross_sales: current[:gross_sales],
      gross_sales_change: percent_change(current[:gross_sales], previous[:gross_sales]),
      net_revenue: current[:net_revenue],
      net_revenue_change: percent_change(current[:net_revenue], previous[:net_revenue]),
      mrr: current[:mrr],
      mrr_change: percent_change(current[:mrr], previous[:mrr]),
      arr: current[:arr],
      arr_change: percent_change(current[:arr], previous[:arr]),
      refund_rate: current[:refund_rate],
      refund_rate_change: percent_change(current[:refund_rate], previous[:refund_rate])
    }
  end

  def sales_trend(interval)
    cache_key = "sales_trend:#{interval}:#{Time.at(@start_date).to_date}:#{Time.at(@end_date).to_date}"
    Rails.cache.fetch(cache_key, expires_in: 15.minutes) do
      charges = Stripe::Charge.list(
        created: { gte: @start_date, lte: @end_date },
        limit: 100
      ).auto_paging_each.to_a

      subscriptions = Stripe::Subscription.list(
        created: { gte: @start_date, lte: @end_date },
        limit: 100
      ).auto_paging_each.to_a

      grouped = case interval
      when :day
          charges.group_by { |c| Time.at(c.created).to_date }
      when :week
          charges.group_by { |c| Time.at(c.created).to_date.cweek }
      when :month
          charges.group_by { |c| Time.at(c.created).strftime("%Y-%m") }
      end

      grouped_subs = case interval
      when :day
          subscriptions.group_by { |s| Time.at(s.created).to_date }
      when :week
          subscriptions.group_by { |s| Time.at(s.created).to_date.cweek }
      when :month
          subscriptions.group_by { |s| Time.at(s.created).strftime("%Y-%m") }
      end

      periods = case interval
      when :day
          (Time.at(@start_date).to_date..Time.at(@end_date).to_date).to_a
      when :week
          ((Time.at(@start_date).to_date.cweek)..(Time.at(@end_date).to_date.cweek)).to_a
      when :month
          start_month = Time.at(@start_date).to_date.beginning_of_month
          end_month = Time.at(@end_date).to_date.beginning_of_month
          months = []
          current = start_month
          while current <= end_month
            months << current.strftime("%Y-%m")
            current = current.next_month
          end
          months
      end

      labels = periods.map do |period|
        case interval
        when :day
          period.strftime("%a")
        when :week
          "Week #{period}"
        when :month
          Date.strptime(period, "%Y-%m").strftime("%b")
        end
      end

      sales_data = periods.map do |period|
        sales = grouped[period]
        sales ? sales.sum { |c| c.amount } / 100.0 : 0
      end

      subs_data = periods.map do |period|
        subs = grouped_subs[period]
        subs ? subs.count : 0
      end

      refunds_data = periods.map do |period|
        sales = grouped[period]
        sales ? sales.sum { |c| c.amount_refunded } / 100.0 : 0
      end

      {
        labels: labels,
        sales: sales_data,
        subscriptions: subs_data,
        refunds: refunds_data
      }
    end
  end

  def recent_purchases(limit = 5)
    Stripe::Charge.list(
      limit: limit,
      created: { gte: 1.month.ago.to_i }
    ).data
  end

  private

  def calculate_kpis(charges)
    gross_sales = charges.sum { |c| c.amount } / 100.0
    refunds = charges.select { |c| c.refunded }
    refund_amount = refunds.sum { |c| c.amount_refunded } / 100.0
    mrr = calculate_mrr

    {
      gross_sales: gross_sales,
      net_revenue: gross_sales - refund_amount,
      mrr: mrr,
      arr: mrr * 12,
      refund_rate: gross_sales.zero? ? 0 : (refund_amount / gross_sales * 100)
    }
  end

  def percent_change(current, previous)
     return 0 if previous.nil? || previous == 0
     result = (((current - previous) / previous.to_f) * 100).round(1)
     result
  end

  def calculate_mrr
    subscriptions = Stripe::Subscription.list(status: "active", limit: 100).auto_paging_each.to_a
    subscriptions.sum { |s| s.items.data.sum { |i| i.price.unit_amount } } / 100.0
  end
end
