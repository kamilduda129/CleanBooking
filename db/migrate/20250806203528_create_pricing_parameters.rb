class CreatePricingParameters < ActiveRecord::Migration[8.0]
  def change
    create_table :pricing_parameters do |t|
      t.string :name, null: false
      t.text :description, null: false
      t.references :agency, null: false, foreign_key: true
      t.datetime :archived_at

      t.timestamps
    end

    add_index :pricing_parameters, :archived_at
  end
end
