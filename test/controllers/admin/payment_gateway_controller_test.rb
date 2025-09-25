require "test_helper"

class Admin::PaymentGatewayControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_payment_gateway_index_url
    assert_response :success
  end
end
