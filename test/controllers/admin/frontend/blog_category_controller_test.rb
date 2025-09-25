require "test_helper"

class Admin::Frontend::BlogCategoryControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_frontend_blog_category_index_url
    assert_response :success
  end
end
