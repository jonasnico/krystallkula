require "test_helper"

class PortalTest < ActionDispatch::IntegrationTest
  test "players can enter through either office link and return from the phone" do
    get root_path
    assert_redirected_to new_session_path

    sign_in_as(User.take)
    get root_path
    assert_select "a[data-office='101'][href='#{spaatelefonen_path}']", count: 2
    get spaatelefonen_path
    assert_select "a[href='#{root_path}']", text: "Til portalen"
  end
end
