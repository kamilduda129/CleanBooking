class CreateServices < ActiveRecord::Migration[8.0]
  def change
    create_table :services do |t|
      t.references :agency, null: false, foreign_key: true
      t.string :name
      t.string :slug
      t.text :description
      t.integer :base_duration
      t.string :pricing_model
      t.decimal :price
      t.decimal :price_from
      t.decimal :price_to
      t.datetime :archived_at

      t.timestamps
    end
  end
end
