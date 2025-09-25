class CreateParticipants < ActiveRecord::Migration[8.0]
  def change
    create_table :participants do |t|
      t.references :conversation, null: false, foreign_key: true
      t.string :user_type
      t.integer :user_id
      t.string :role
      t.datetime :last_read_at

      t.timestamps
    end
  end
end
