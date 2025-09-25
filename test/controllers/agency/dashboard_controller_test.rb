require "test_helper"

class Agency::DashboardControllerTest < ActionDispatch::IntegrationTest
  test "should get home" do
    get agency_dashboard_home_url
    assert_response :success
  end
end
