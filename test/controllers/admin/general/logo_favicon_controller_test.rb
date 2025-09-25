require "test_helper"

class Admin::General::LogoFaviconControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_general_logo_favicon_index_url
    assert_response :success
  end
end
