class Invitation < ApplicationRecord
  belongs_to :user, optional: true

  scope :active, -> { where(revoked_at: nil, used_at: nil).where("expires_at > ?", Time.current) }

  def active?
    revoked_at.nil? && used_at.nil? && expires_at.future?
  end

  def token
    signed_id(expires_at: expires_at, purpose: :invitation)
  end
end
