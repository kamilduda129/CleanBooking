require "test_helper"

class Admin::Frontend::SeoSettingsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_frontend_seo_settings_index_url
    assert_response :success
  end
end
