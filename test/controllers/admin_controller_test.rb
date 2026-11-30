require "test_helper"

class AdminControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    sign_in users(:admin)

    get admin_url
    assert_response :success
  end

  test "guest is redirected to sign in" do
    get admin_url
    assert_redirected_to new_user_session_path
  end
end