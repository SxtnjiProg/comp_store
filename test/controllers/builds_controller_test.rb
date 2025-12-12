require "test_helper"

class BuildsControllerTest < ActionDispatch::IntegrationTest
  test "should get show" do
    get builds_show_url
    assert_response :success
  end

  test "should get add_component" do
    get builds_add_component_url
    assert_response :success
  end

  test "should get remove_component" do
    get builds_remove_component_url
    assert_response :success
  end
end
