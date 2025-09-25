class RemoveAvatarFromCleaners < ActiveRecord::Migration[8.0]
  def change
    remove_column :cleaners, :avatar, :string
  end
end
