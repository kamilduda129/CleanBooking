require "test_helper"

class Admin::DomainsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_domains_index_url
    assert_response :success
  end
end
