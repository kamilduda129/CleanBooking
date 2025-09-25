class CreatePricingParameterValues < ActiveRecord::Migration[8.0]
  def change
    create_table :pricing_parameter_values do |t|
      t.string :name, null: false
      t.text :description, null: false
      t.references :pricing_parameter, null: false, foreign_key: true

      t.timestamps
    end
  end
end
