class Agency::DomainController < ApplicationController
  layout "agency"
  before_action :set_agency
  before_action :set_api_key, only: [ :delete_api_key ]

  def index
    @api_keys = @agency.api_keys.active.order(created_at: :desc)
    @pricing_parameters = @agency.pricing_parameters.active.ordered
  end

  def api_keys
  end

  def pricing_parameters
    @pricing_parameters = @agency.pricing_parameters.active.ordered
  end

  def create_pricing_parameter
    @pricing_parameter = @agency.pricing_parameters.build(pricing_parameter_params)

    if @pricing_parameter.save
      respond_to do |format|
        format.html { redirect_to agency_domain_path(anchor: "pricing-parameters"), notice: "Pricing parameter '#{@pricing_parameter.name}' created successfully." }
        format.json { render json: { success: true, pricing_parameter: @pricing_parameter.as_json(only: [ :id, :name, :description, :created_at ]) } }
      end
    else
      respond_to do |format|
        format.html { redirect_to agency_domain_path(anchor: "pricing-parameters"), alert: "Failed to create pricing parameter: #{@pricing_parameter.errors.full_messages.join(', ')}" }
        format.json { render json: { success: false, errors: @pricing_parameter.errors.full_messages } }
      end
    end
  end

  def delete_pricing_parameter
    @pricing_parameter = @agency.pricing_parameters.find(params[:parameter_id])

    if @pricing_parameter.archive!
      respond_to do |format|
        format.html { redirect_to agency_domain_path(anchor: "pricing-parameters"), notice: "Pricing parameter '#{@pricing_parameter.name}' archived successfully." }
        format.json { render json: { success: true } }
      end
    else
      respond_to do |format|
        format.html { redirect_to agency_domain_path(anchor: "pricing-parameters"), alert: "Failed to archive pricing parameter." }
        format.json { render json: { success: false, errors: @pricing_parameter.errors.full_messages } }
      end
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to agency_domain_path(anchor: "pricing-parameters"), alert: "Pricing parameter not found"
  end

  def update_pricing_parameter
    @pricing_parameter = @agency.pricing_parameters.find(params[:parameter_id])

    if @pricing_parameter.update(update_pricing_parameter_params)
      respond_to do |format|
        format.html { redirect_to agency_domain_path(anchor: "pricing-parameters"), notice: "Pricing parameter '#{@pricing_parameter.name}' updated successfully." }
        format.json { render json: { success: true, pricing_parameter: @pricing_parameter.as_json(only: [ :id, :name, :description, :created_at ]) } }
      end
    else
      respond_to do |format|
        format.html { redirect_to agency_domain_path(anchor: "pricing-parameters"), alert: "Failed to update pricing parameter: #{@pricing_parameter.errors.full_messages.join(', ')}" }
        format.json { render json: { success: false, errors: @pricing_parameter.errors.full_messages } }
      end
    end
  rescue ActiveRecord::RecordNotFound
    redirect_to agency_domain_path(anchor: "pricing-parameters"), alert: "Pricing parameter not found"
  end

  def generate_api_key
    Rails.logger.info "Generate API Key - Params: #{params.inspect}"

    @api_key = @agency.api_keys.build(api_key_params)
    Rails.logger.info "API Key object: #{@api_key.inspect}"
    Rails.logger.info "API Key valid? #{@api_key.valid?}"
    Rails.logger.info "API Key errors: #{@api_key.errors.full_messages}" unless @api_key.valid?

    if @api_key.save
      respond_to do |format|
        format.html { redirect_to agency_domain_path, notice: "API key '#{@api_key.name}' generated successfully." }
        format.json { render json: { success: true, api_key: @api_key.as_json(only: [ :id, :name, :key_type, :created_at ]) } }
      end
    else
      respond_to do |format|
        format.html { redirect_to agency_domain_path, alert: "Failed to generate API key: #{@api_key.errors.full_messages.join(', ')}" }
        format.json { render json: { success: false, errors: @api_key.errors.full_messages } }
      end
    end
  end

  def delete_api_key
    if @api_key.revoke!
      respond_to do |format|
        format.html { redirect_to agency_domain_path, notice: "API key '#{@api_key.name}' revoked successfully." }
        format.json { render json: { success: true } }
      end
    else
      respond_to do |format|
        format.html { redirect_to agency_domain_path, alert: "Failed to revoke API key." }
        format.json { render json: { success: false, errors: @api_key.errors.full_messages } }
      end
    end
  end

  def get_api_key_value
    @api_key = @agency.api_keys.find(params[:id])

    if @api_key.active?
      render json: {
        success: true,
        full_key: @api_key.full_key,
        masked_key: @api_key.masked_key
      }
    else
      render json: { success: false, error: "API key is revoked" }
    end
  rescue ActiveRecord::RecordNotFound
    render json: { success: false, error: "API key not found" }
  end

  private

  def set_agency
    @agency = Agency.find_by(subdomain: request.subdomain)
    redirect_to root_path unless @agency
  end

  def set_api_key
    @api_key = @agency.api_keys.find(params[:key_id])
  rescue ActiveRecord::RecordNotFound
    redirect_to agency_domain_path, alert: "API key not found"
  end

  def api_key_params
    {
      name: params[:api_key_name],
      key_type: params[:api_key_type]
    }
  end

  def pricing_parameter_params
    {
      name: params[:parameter_name],
      description: params[:parameter_description],
      parameter_type: params[:parameter_type] || "custom",
      pricing_parameter_values_attributes: parse_parameter_values(params[:parameter_values])
    }
  end

  def update_pricing_parameter_params
    {
      name: params[:parameter_name],
      description: params[:parameter_description],
      pricing_parameter_values_attributes: parse_update_parameter_values(params[:parameter_values])
    }
  end

  private

  def parse_parameter_values(values_json)
    return [] if values_json.blank?

    begin
      values = JSON.parse(values_json)
      values.map.with_index do |value, index|
        {
          name: value["name"],
          description: value["description"]
        }
      end
    rescue JSON::ParserError
      []
    end
  end

  def parse_update_parameter_values(values_json)
    return [] if values_json.blank?

    begin
      values = JSON.parse(values_json)
      values.map.with_index do |value, index|
        {
          id: value["id"],
          name: value["name"],
          description: value["description"],
          _destroy: value["_destroy"] || false
        }
      end
    rescue JSON::ParserError
      []
    end
  end
end
