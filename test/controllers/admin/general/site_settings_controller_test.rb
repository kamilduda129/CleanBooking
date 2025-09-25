require "test_helper"

class Admin::General::SiteSettingsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_general_site_settings_index_url
    assert_response :success
  end
end
