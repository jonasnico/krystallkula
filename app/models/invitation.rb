class Invitation < ApplicationRecord
  GROUP_TTL = 1.week
  PERSONAL_TTL = 30.minutes

  belongs_to :user, optional: true

  scope :active, -> { where(revoked_at: nil, used_at: nil).where("expires_at > ?", Time.current) }

  def self.issue!(user: nil)
    transaction do
      active.where(user: user).update_all(revoked_at: Time.current)
      create!(user: user, expires_at: (user ? PERSONAL_TTL : GROUP_TTL).from_now)
    end
  end

  def active?
    revoked_at.nil? && used_at.nil? && expires_at.future?
  end

  def token
    signed_id(expires_at: expires_at, purpose: :invitation)
  end

  def redeem_existing_user!
    update!(used_at: Time.current)
    user.sessions.delete_all
    user
  end
end
