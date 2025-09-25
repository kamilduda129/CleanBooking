require "test_helper"

class Admin::Manage::TicketsControllerTest < ActionDispatch::IntegrationTest
  test "should get user" do
    get admin_manage_tickets_user_url
    assert_response :success
  end
end
