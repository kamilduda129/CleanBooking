class Admin::DashboardController < ApplicationController
  layout "admin"
  include ActionView::Helpers::NumberHelper

  def index
    @page_title = "Dashboard"
    @range = params[:range] || "7d"

    @kpis = cached_kpis(@range)
    @recent_purchases = StripeAnalyticsService.new(start_date: 1.month.ago, end_date: Time.zone.now).recent_purchases(5)
  end

  def kpis
    range = params[:range] || "7d"
    kpis_data = cached_kpis(range)
    render json: kpis_data
  end

  def sales_trend
    range = params[:range] || "7d"
    start_date, end_date = parse_range(range)
    interval = case range
    when "7d" then :day
    when "30d" then :week
    when "90d", "6mo", "ytd" then :month
    else :day
    end

    trend = StripeAnalyticsService.new(start_date: start_date, end_date: end_date).sales_trend(interval)
    render json: trend
  end

  def all_purchases
    @all_purchases = StripeAnalyticsService.new(start_date: 1.year.ago, end_date: Time.zone.now).recent_purchases(100)
  end

  private

  def cached_kpis(range)
    cache_key = "kpis:#{range}:#{Time.zone.today}"

    Rails.cache.fetch(cache_key, expires_in: 15.minutes) do
      start_date, end_date = parse_range(range)
      StripeAnalyticsService.new(start_date: start_date, end_date: end_date).kpis
    end
  end

  def parse_range(range)
    end_date = Time.zone.today
    start_date =
      case range
      when "7d" then end_date - 6.days
      when "30d" then end_date - 29.days
      when "90d" then end_date - 89.days
      when "6mo" then end_date - 5.months
      when "ytd" then end_date.beginning_of_year
      else end_date - 29.days
      end
    [ start_date, end_date ]
  end
end
