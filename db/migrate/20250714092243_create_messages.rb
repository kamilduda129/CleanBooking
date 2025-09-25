class CreateMessages < ActiveRecord::Migration[8.0]
  def change
    create_table :messages do |t|
      t.references :conversation, null: false, foreign_key: true
      t.string :sender_type
      t.integer :sender_id
      t.text :content
      t.datetime :read_at

      t.timestamps
    end
  end
end
