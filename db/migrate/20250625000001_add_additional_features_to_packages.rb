class AddAdditionalFeaturesToPackages < ActiveRecord::Migration[8.0]
  def change
    add_column :packages, :custom_domain, :string
    add_column :packages, :multiple_theme, :string
    add_column :packages, :support, :string
    add_column :packages, :qr_code, :string
    add_column :packages, :facebook_pixel, :string
    add_column :packages, :google_analytics, :string
    add_column :packages, :is_featured, :boolean, default: false
    add_column :packages, :description, :text
  end
end
