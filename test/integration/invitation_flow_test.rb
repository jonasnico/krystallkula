require "test_helper"

class InvitationFlowTest < ActionDispatch::IntegrationTest
  setup do
    @host = users(:one)
    @invitation = Invitation.create!(expires_at: 1.week.from_now)
  end

  test "friends can use the same link to get separate passwordless profiles and stay signed in" do
    get invitation_path(token: @invitation.token)
    assert_response :success
    assert_select "label", text: "Kallenavn"
    assert_select "input[type=password]", count: 0
    assert_nil cookies[:session_id]

    assert_difference("User.players.count", 2) do
      post invitation_path, params: { token: @invitation.token, user: { nickname: "  Jonas  " } }
      assert_redirected_to spaatelefonen_path
      follow_redirect!
      assert_select ".account span", text: "Jonas"

      friend = open_session
      friend.post invitation_path, params: { token: @invitation.token, user: { nickname: "Kari" } }
      assert_equal 303, friend.response.status
      friend.get root_path
      assert_includes friend.response.body, "<span>Kari</span>"
    end

    player = User.players.find_by!(nickname: "Jonas")
    assert_nil player.password_digest
    assert_nil @invitation.reload.used_at

    assert_no_difference("User.count") do
      get invitation_path(token: @invitation.token)
      assert_redirected_to spaatelefonen_path
    end
  end

  test "a case or whitespace variant of a nickname cannot create a profile or sign in" do
    User.create!(nickname: "Åse")

    assert_no_difference("User.count") do
      post invitation_path, params: { token: @invitation.token, user: { nickname: "  A\u030ASE  " } }
    end

    assert_response :unprocessable_content
    assert_select "[role=alert]", text: "Kallenavnet er tatt. Velg et annet."
    assert_nil cookies[:session_id]
  end

  test "a host can rotate or close the group link and expired links cannot be used" do
    sign_in_as(@host)

    post invitation_links_path
    follow_redirect!
    link = Invitation.active.find_by!(user: nil)
    assert_select "input[readonly][value=?]", invitation_url(token: link.token)
    assert_not @invitation.reload.active?
    assert_includes @response.headers["Cache-Control"], "no-store"

    delete invitation_link_path(link)
    assert_not link.reload.active?

    sign_out
    get invitation_path(token: link.token)
    assert_response :not_found

    expired = Invitation.create!(expires_at: 1.second.ago)
    assert_no_difference("User.count") do
      post invitation_path, params: { token: expired.token, user: { nickname: "Maja" } }
    end
    assert_response :not_found

    get invitation_path
    assert_response :not_found
  end

  test "a player cannot manage invitations" do
    sign_in_as(User.create!(nickname: "Jonas"))

    get invitation_links_path
    assert_response :forbidden

    assert_no_difference("Invitation.count") do
      post invitation_links_path
    end
    assert_response :forbidden

    delete invitation_link_path(@invitation)
    assert_response :forbidden
    assert @invitation.reload.active?
  end

  test "a personal link restores the original profile once and signs out old sessions" do
    player = User.create!(nickname: "Jonas")
    old_session = player.sessions.create!
    sign_in_as(@host)

    post invitation_links_path, params: { user_id: player.id }
    old_link = Invitation.active.find_by!(user: player)
    post invitation_links_path, params: { user_id: player.id }
    link = Invitation.active.find_by!(user: player)
    assert_not old_link.reload.active?

    new_browser = open_session
    new_browser.get invitation_path(token: link.token)
    assert_equal 200, new_browser.response.status
    assert_nil link.reload.used_at
    assert_includes new_browser.response.body, "Hei, Jonas!"

    assert_no_difference("User.count") do
      new_browser.post invitation_path, params: { token: link.token }
    end
    assert_equal 303, new_browser.response.status
    assert link.reload.used_at
    assert_not Session.exists?(old_session.id)
    assert_equal 1, player.sessions.count
    new_browser.get root_path
    assert_includes new_browser.response.body, "<span>Jonas</span>"

    replay = open_session
    assert_no_difference("Session.count") { replay.post invitation_path, params: { token: link.token } }
    assert_equal 404, replay.response.status
  end
end
