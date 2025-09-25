class AddAvatarToCleaners < ActiveRecord::Migration[8.0]
  def change
    add_column :cleaners, :avatar, :string
  end
end
