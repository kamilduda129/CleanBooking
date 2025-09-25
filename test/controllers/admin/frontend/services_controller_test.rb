require "test_helper"

class Admin::Frontend::ServicesControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_frontend_services_index_url
    assert_response :success
  end
end
