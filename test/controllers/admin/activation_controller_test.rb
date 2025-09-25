require "test_helper"

class Admin::ActivationControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_activation_index_url
    assert_response :success
  end
end
