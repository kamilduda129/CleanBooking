class CreateServiceCategoryAssignments < ActiveRecord::Migration[8.0]
  def change
    create_table :service_category_assignments do |t|
      t.references :service, null: false, foreign_key: true
      t.references :service_category, null: false, foreign_key: true

      t.timestamps
    end
  end
end
