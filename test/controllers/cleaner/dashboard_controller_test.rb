require "test_helper"

class Cleaner::DashboardControllerTest < ActionDispatch::IntegrationTest
  test "should get home" do
    get cleaner_dashboard_home_url
    assert_response :success
  end
end
