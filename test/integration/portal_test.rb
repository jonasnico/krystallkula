require "test_helper"

class PortalTest < ActionDispatch::IntegrationTest
  test "guests can explore the portal but not access predictions" do
    get root_path
    assert_response :success
    assert_select ".account", count: 0
    assert_select "nav a[href='#{spaatelefonen_path}']", text: /invitasjon/

    get spaatelefonen_path
    assert_redirected_to new_session_path
    follow_redirect!
    assert_select "a[href='#{root_path}']", text: "Til Krystallkula"
  end

  test "the portal link and favicon use the same versioned logo" do
    get new_session_path
    logo = css_select(".portal-link img").first["src"]
    assert_match %r{/assets/icon-[a-f0-9]+\.svg}, logo
    assert_select "link[rel=icon][href=?]", logo
  end

  test "players can enter through either office link and return from the phone" do
    sign_in_as(User.take)
    get root_path
    assert_select "a[data-office='101'][href='#{spaatelefonen_path}']", count: 2
    get spaatelefonen_path
    assert_select "a[href='#{root_path}']", text: "Til Krystallkula"
  end
end
