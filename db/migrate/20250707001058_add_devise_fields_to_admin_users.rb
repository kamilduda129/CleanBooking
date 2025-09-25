class AddDeviseFieldsToAdminUsers < ActiveRecord::Migration[7.0]
  def change
    # Add Devise fields
    add_column :admin_users, :encrypted_password, :string, null: false, default: "" unless column_exists?(:admin_users, :encrypted_password)
    add_column :admin_users, :reset_password_token, :string unless column_exists?(:admin_users, :reset_password_token)
    add_column :admin_users, :reset_password_sent_at, :datetime unless column_exists?(:admin_users, :reset_password_sent_at)
    add_column :admin_users, :remember_created_at, :datetime unless column_exists?(:admin_users, :remember_created_at)

    add_index :admin_users, :reset_password_token, unique: true unless index_exists?(:admin_users, :reset_password_token)

    # Remove old password_digest if present
    if column_exists?(:admin_users, :password_digest)
      remove_column :admin_users, :password_digest
    end
  end
end
