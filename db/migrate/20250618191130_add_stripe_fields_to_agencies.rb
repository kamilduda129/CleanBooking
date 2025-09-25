class AddStripeFieldsToAgencies < ActiveRecord::Migration[8.0]
  def change
    add_column :agencies, :stripe_customer_id, :string
    add_column :agencies, :stripe_subscription_id, :string

    rename_column :agencies, :status, :subscription_status
  end
end
