require "test_helper"

class Admin::Frontend::TestimonialsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_frontend_testimonials_index_url
    assert_response :success
  end
end
