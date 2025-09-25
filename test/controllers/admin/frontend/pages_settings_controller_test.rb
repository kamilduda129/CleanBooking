require "test_helper"

class Admin::Frontend::PagesSettingsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_frontend_pages_settings_index_url
    assert_response :success
  end
end
