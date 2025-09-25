class CreateServiceCategories < ActiveRecord::Migration[8.0]
  def change
    create_table :service_categories do |t|
      t.references :agency, null: false, foreign_key: true
      t.string :name
      t.text :description
      t.integer :display_order

      t.timestamps
    end
  end
end
