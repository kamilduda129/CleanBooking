class CacheKpiDataJob < ApplicationJob
  queue_as :default

  def perform
    ranges = [ "7d", "30d", "90d", "6mo", "ytd" ]

    ranges.each do |range|
      end_date = Time.zone.today
      start_date = parse_range(range, end_date)

      analytics = StripeAnalyticsService.new(start_date: start_date, end_date: end_date)
      cache_key = "kpis:#{range}:#{end_date.to_date}"

      Rails.cache.write(cache_key, analytics.kpis, expires_in: 1.hour)
    end
  end

  private

  def parse_range(range, end_date)
    case range
    when "7d" then end_date - 6.days
    when "30d" then end_date - 29.days
    when "90d" then end_date - 89.days
    when "6mo" then end_date - 5.months
    when "ytd" then end_date.beginning_of_year
    else end_date - 29.days
    end
  end
end
