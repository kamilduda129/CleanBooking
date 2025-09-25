require "test_helper"

class Admin::Manage::OrdersControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_manage_orders_index_url
    assert_response :success
  end
end
