require "test_helper"

class Customer::DashboardControllerTest < ActionDispatch::IntegrationTest
  test "should get home" do
    get customer_dashboard_home_url
    assert_response :success
  end
end
