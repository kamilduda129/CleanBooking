class AddFirstNameLastNameToCustomers < ActiveRecord::Migration[8.0]
  def up
    # Add new columns
    add_column :customers, :first_name, :string
    add_column :customers, :last_name, :string

    # Migrate existing data
    Customer.reset_column_information
    Customer.find_each do |customer|
      if customer.name.present?
        name_parts = customer.name.split(' ', 2)
        customer.update_columns(
          first_name: name_parts[0] || '',
          last_name: name_parts[1] || ''
        )
      else
        customer.update_columns(
          first_name: '',
          last_name: ''
        )
      end
    end

    # Remove old name column
    remove_column :customers, :name
  end

  def down
    # Add back the name column
    add_column :customers, :name, :string

    # Combine first_name and last_name back to name
    Customer.reset_column_information
    Customer.find_each do |customer|
      full_name = [ customer.first_name, customer.last_name ].compact.join(' ')
      customer.update_column(:name, full_name)
    end

    # Remove new columns
    remove_column :customers, :first_name
    remove_column :customers, :last_name
  end
end
