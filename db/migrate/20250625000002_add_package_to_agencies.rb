class AddPackageToAgencies < ActiveRecord::Migration[8.0]
  def change
    add_reference :agencies, :package, null: true, foreign_key: true
  end
end
