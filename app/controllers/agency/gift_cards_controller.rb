require "csv"

class Agency::GiftCardsController < ApplicationController
  layout "agency"
  before_action :set_agency
  before_action :set_gift_card, only: [ :show, :edit, :update, :destroy ]

  def index
    @gift_cards = @agency.gift_cards.includes(:gift_card_transactions)

    # Apply status filter
    if params[:status].present? && params[:status] != "all"
      @gift_cards = @gift_cards.by_status(params[:status])
    end

    # Apply search
    if params[:search].present?
      search_term = "%#{params[:search]}%"
      @gift_cards = @gift_cards.where(
        "code ILIKE ? OR recipient_name ILIKE ? OR recipient_email ILIKE ?",
        search_term, search_term, search_term
      )
    end

    # Apply date filters
    if params[:date_from].present?
      @gift_cards = @gift_cards.where("created_at >= ?", Date.parse(params[:date_from]).beginning_of_day)
    end

    if params[:date_to].present?
      @gift_cards = @gift_cards.where("created_at <= ?", Date.parse(params[:date_to]).end_of_day)
    end

    # Order by created_at desc
    @gift_cards = @gift_cards.order(created_at: :desc)

    # Pagination
    @gift_cards = @gift_cards.page(params[:page]).per(5)

    # Calculate summary statistics
    @total_active = @agency.gift_cards.active.count
    @total_balance = @agency.gift_cards.active.sum(:balance)
    @total_redeemed = @agency.gift_cards.redeemed.count
    @total_expired = @agency.gift_cards.expired.count
  end

  def show
    @transactions = @gift_card.gift_card_transactions.order(created_at: :desc)
  end

  def new
    @gift_card = @agency.gift_cards.new
  end

  def create
    @gift_card = @agency.gift_cards.new(gift_card_params)

    if @gift_card.save
      # Send email if requested
      if params[:send_email] == "true"
        # TODO: Implement email sending
        @gift_card.update(email_sent: true, sent_at: Time.current)
      end

      redirect_to agency_gift_cards_path, notice: "Gift card created successfully."
    else
      redirect_to agency_gift_cards_path, alert: "Failed to create gift card. Please check all required fields."
    end
  end

  def edit
  end

  def update
    if @gift_card.update(gift_card_params)
      redirect_to agency_gift_cards_path, notice: "Gift card updated successfully."
    else
      redirect_to agency_gift_card_path(@gift_card), alert: "Failed to update gift card. Please check all required fields."
    end
  end

  def destroy
    @gift_card.destroy
    redirect_to agency_gift_cards_path, notice: "Gift card deleted successfully."
  end

  def export
    @gift_cards = @agency.gift_cards.includes(:gift_card_transactions)

    # Apply same filters as index
    if params[:status].present? && params[:status] != "all"
      @gift_cards = @gift_cards.by_status(params[:status])
    end

    if params[:search].present?
      search_term = "%#{params[:search]}%"
      @gift_cards = @gift_cards.where(
        "code ILIKE ? OR recipient_name ILIKE ? OR recipient_email ILIKE ?",
        search_term, search_term, search_term
      )
    end

    # Apply date filters
    if params[:date_from].present?
      @gift_cards = @gift_cards.where("created_at >= ?", Date.parse(params[:date_from]).beginning_of_day)
    end

    if params[:date_to].present?
      @gift_cards = @gift_cards.where("created_at <= ?", Date.parse(params[:date_to]).end_of_day)
    end

    @gift_cards = @gift_cards.order(created_at: :desc)

    respond_to do |format|
      format.csv do
        send_data generate_csv, filename: "gift_cards_#{Date.current}.csv"
      end
    end
  end

  private

  def set_agency
    @agency = Agency.find_by(subdomain: request.subdomain)
    redirect_to root_path unless @agency
  end

  def set_gift_card
    @gift_card = @agency.gift_cards.find(params[:id])
  end

  def gift_card_params
    params.require(:gift_card).permit(
      :amount, :recipient_name, :recipient_email,
      :personal_message, :expires_at
    )
  end

  def generate_csv
    CSV.generate(headers: true) do |csv|
      csv << [
        "Gift Card Code", "Gift Card ID", "Amount", "Balance", "Recipient Name",
        "Recipient Email", "Personal Message", "Created Date", "Expiry Date",
        "Days Until Expiry", "Status", "Email Sent", "Sent Date"
      ]

      @gift_cards.each do |gift_card|
        csv << [
          gift_card.code,
          gift_card.gift_card_id,
          gift_card.amount.to_f,
          gift_card.balance.to_f,
          gift_card.recipient_name,
          gift_card.recipient_email,
          gift_card.personal_message.presence || "N/A",
          gift_card.created_at.strftime("%Y-%m-%d %H:%M"),
          gift_card.expires_at.strftime("%Y-%m-%d"),
          gift_card.days_until_expiry,
          gift_card.status_text,
          gift_card.email_sent? ? "Yes" : "No",
          gift_card.sent_at&.strftime("%Y-%m-%d %H:%M") || "N/A"
        ]
      end
    end
  end
end
