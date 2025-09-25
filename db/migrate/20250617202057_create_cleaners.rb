class CreateCleaners < ActiveRecord::Migration[8.0]
  def change
    create_table :cleaners do |t|
      t.references :agency, null: false, foreign_key: true
      t.string :email
      t.string :name
      t.string :phone
      t.text :bio
      t.string :avatar_url
      t.string :status
      t.string :socials

      t.timestamps
    end
  end
end
