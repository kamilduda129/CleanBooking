require "test_helper"

class Admin::General::EmailConfigControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_general_email_config_index_url
    assert_response :success
  end
end
