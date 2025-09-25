require "test_helper"

class Admin::General::CookieConsentControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_general_cookie_consent_index_url
    assert_response :success
  end
end
