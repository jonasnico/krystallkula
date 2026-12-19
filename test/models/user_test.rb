require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "requires password for hosts but not for players" do
    host = User.new(email_address: "ny@example.com")
    assert_not host.valid?
    assert_includes host.errors[:password], "can't be blank"

    player = User.new(nickname: "NySpiller")
    assert player.valid?
  end
end
