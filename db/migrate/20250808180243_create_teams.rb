class CreateTeams < ActiveRecord::Migration[8.0]
  def change
    create_table :teams do |t|
      t.string :name, null: false
      t.references :agency, null: false, foreign_key: true

      t.timestamps
    end

    add_index :teams, [ :agency_id, :name ], unique: true
  end
end
