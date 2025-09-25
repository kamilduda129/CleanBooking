require "test_helper"

class Admin::Frontend::ManageBlogControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_frontend_manage_blog_index_url
    assert_response :success
  end
end
