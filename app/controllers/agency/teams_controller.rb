class Agency::TeamsController < ApplicationController
  layout "agency"
  before_action :set_agency
  before_action :set_team, only: [ :show, :edit, :update, :destroy ]

  def index
    @teams = @agency.teams.includes(:cleaners).ordered
  end

  def show
  end

  def new
    @team = @agency.teams.new
  end

  def create
    @team = @agency.teams.new(team_params)

    if @team.save
      if params[:cleaner_ids].present?
        cleaner_ids = params[:cleaner_ids].reject(&:blank?)
        cleaner_ids.each do |cleaner_id|
          @team.team_members.create(cleaner_id: cleaner_id)
        end
      end

      redirect_to agency_teams_path, notice: "Team created successfully."
    else
      if @team.errors[:name].include?("Team name already exists. Please choose a different name.")
        redirect_to agency_teams_path, alert: "Team name already exists. Please choose a different name."
      else
        error_message = @team.errors.full_messages.join(", ")
        redirect_to agency_teams_path, alert: "Failed to create team: #{error_message}"
      end
    end
  end

  def edit
  end

  def update
    if @team.update(team_params)
      if params[:cleaner_ids].present?
        @team.team_members.destroy_all

        cleaner_ids = params[:cleaner_ids].reject(&:blank?)
        cleaner_ids.each do |cleaner_id|
          @team.team_members.create(cleaner_id: cleaner_id)
        end
      end

      redirect_to agency_teams_path, notice: "Team updated successfully."
    else
      if @team.errors[:name].include?("Team name already exists. Please choose a different name.")
        redirect_to agency_teams_path, alert: "Team name already exists. Please choose a different name."
      else
        error_message = @team.errors.full_messages.join(", ")
        redirect_to agency_teams_path, alert: "Failed to update team: #{error_message}"
      end
    end
  end

  def destroy
    @team.destroy
    redirect_to agency_teams_path, notice: "Team deleted successfully."
  end

  def search_cleaners
    @cleaners = @agency.cleaners.active.ordered
    if params[:search].present?
      search_term = "%#{params[:search]}%"
      @cleaners = @cleaners.where(
        "first_name ILIKE ? OR last_name ILIKE ? OR email ILIKE ?",
        search_term, search_term, search_term
      )
    end
    @cleaners = @cleaners.limit(10)

    render json: @cleaners.map { |cleaner|
      {
        id: cleaner.id,
        name: cleaner.full_name,
        email: cleaner.email,
        avatar_url: cleaner.avatar_url
      }
    }
  end

  private

  def set_agency
    @agency = Agency.find_by(subdomain: request.subdomain)
    redirect_to root_path unless @agency
  end

  def set_team
    @team = @agency.teams.find(params[:id])
  end

  def team_params
    params.require(:team).permit(:name)
  end
end
