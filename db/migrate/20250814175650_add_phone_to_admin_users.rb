class AddPhoneToAdminUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :admin_users, :phone, :string
  end
end
