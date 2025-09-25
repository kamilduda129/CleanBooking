require "test_helper"

class Agency::BookingsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get agency_bookings_index_url
    assert_response :success
  end
end
