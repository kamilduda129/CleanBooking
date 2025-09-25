class RemoveNameFromCleaners < ActiveRecord::Migration[8.0]
  def change
    remove_column :cleaners, :name, :string
  end
end
