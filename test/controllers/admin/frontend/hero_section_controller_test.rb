require "test_helper"

class Admin::Frontend::HeroSectionControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_frontend_hero_section_index_url
    assert_response :success
  end
end
