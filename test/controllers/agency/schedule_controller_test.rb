require "test_helper"

class Agency::ScheduleControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get agency_schedule_index_url
    assert_response :success
  end
end
