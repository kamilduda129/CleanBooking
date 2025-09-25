class AddArchivedAtToPricingParameters < ActiveRecord::Migration[8.0]
  def change
    add_column :pricing_parameters, :archived_at, :datetime
  end
end
