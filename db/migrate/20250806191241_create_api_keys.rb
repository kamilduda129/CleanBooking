class CreateApiKeys < ActiveRecord::Migration[8.0]
  def change
    create_table :api_keys do |t|
      t.string :name, null: false
      t.string :key_type, null: false
      t.string :key_prefix, null: false
      t.string :key_value, null: false
      t.references :agency, null: false, foreign_key: true
      t.datetime :revoked_at
      t.datetime :last_used_at

      t.timestamps
    end

    add_index :api_keys, :key_value, unique: true
    add_index :api_keys, [ :agency_id, :key_type ]
    add_index :api_keys, :revoked_at
  end
end
