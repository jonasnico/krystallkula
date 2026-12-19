class User < ApplicationRecord
  NICKNAME_LIMIT = 32

  has_secure_password validations: false, reset_token: false
  has_many :sessions, dependent: :destroy

  normalizes :email_address, with: ->(e) { e.strip.downcase }
  normalizes :nickname, with: ->(name) { name.strip.unicode_normalize }
  before_validation { self.nickname_key = nickname.presence&.downcase(:fold) }

  scope :hosts, -> { where.not(email_address: nil) }
  scope :players, -> { where(email_address: nil) }

  validates :email_address, presence: true, if: -> { password_digest.present? }
  validates :password, presence: true, if: -> { host? && password_digest.blank? }
  validates :password, length: { maximum: ActiveModel::SecurePassword::MAX_PASSWORD_LENGTH_ALLOWED }, allow_nil: true
  validates :password, confirmation: true, allow_blank: true
  validates :nickname, presence: { message: "Skriv inn et kallenavn." }, unless: :host?
  validates :nickname, length: { maximum: NICKNAME_LIMIT, message: "Bruk maks %{count} tegn." }, allow_nil: true
  validates :nickname_key, uniqueness: { message: "Kallenavnet er tatt. Velg et annet." }, allow_nil: true

  def host?
    !email_address.nil?
  end
end
