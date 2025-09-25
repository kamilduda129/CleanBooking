class AddDefaultToParameterType < ActiveRecord::Migration[8.0]
  def change
    change_column_default :pricing_parameters, :parameter_type, from: nil, to: 'custom'
  end
end
