class Question < ApplicationRecord
  CANCELLATION_REASON_LIMIT = 200
  RESULT_RULE_LIMIT = 400

  belongs_to :author, class_name: "User"
  belongs_to :result_option, class_name: "AnswerOption", optional: true
  has_many :answer_options, -> { order(:id) }, inverse_of: :question, dependent: :destroy
  has_many :picks, dependent: :restrict_with_exception

  accepts_nested_attributes_for :answer_options, reject_if: :all_blank, allow_destroy: true

  normalizes :title, :source_url, :cancellation_reason, with: -> { _1.strip }
  normalizes :result_rule, with: -> { _1.strip.presence }

  validates :title, presence: { message: "Skriv inn et spørsmål." }
  validates :result_rule, length: { maximum: RESULT_RULE_LIMIT, message: "Bruk maks %{count} tegn på fasitregelen." }, allow_nil: true
  validates :locks_at, comparison: { greater_than: -> { Time.current }, message: "Velg en frist i framtiden." },
    if: -> { new_record? || will_save_change_to_locks_at? }
  validates :answer_options, length: { minimum: 2, message: "Legg inn minst to svaralternativer." }
  validates :cancellation_reason, presence: { message: "Skriv hvorfor du avlyser spørsmålet." },
    length: { maximum: CANCELLATION_REASON_LIMIT, message: "Bruk maks %{count} tegn." }, if: :cancelled?
  validate :valid_source
  validate :distinct_answer_options
  validate :valid_result, if: :will_save_change_to_result_option_id?

  def locked?
    locks_at <= Time.current
  end

  def resolved?
    result_option_id.present?
  end

  def cancelled?
    cancelled_at.present?
  end

  def answer_unavailable_reason
    return "Spørsmålet er avlyst." if cancelled?

    "Fristen har gått ut." if locked?
  end

  def editable?(has_picks: nil)
    return false if cancelled? || resolved? || locked?

    has_picks.nil? ? !picks.exists? : !has_picks
  end

  def cancellable?(has_picks: nil)
    return false if cancelled? || resolved?
    return true if locked?

    has_picks.nil? ? picks.exists? : has_picks
  end

  private
    def valid_source
      uri = URI.parse(source_url.to_s)
      return if uri.is_a?(URI::HTTPS) && uri.host.present?

      errors.add(:source_url, "Oppgi en gyldig kilde med https://.")
    rescue URI::InvalidURIError
      errors.add(:source_url, "Oppgi en gyldig kilde med https://.")
    end

    def distinct_answer_options
      labels = answer_options.reject(&:marked_for_destruction?).map { |option| option.label.to_s.downcase }
      errors.add(:answer_options, "Svaralternativene må være ulike.") if labels.uniq.size != labels.size
    end

    def valid_result
      if result_option_id_in_database.present?
        errors.add(:base, "Fasiten er allerede publisert.")
      elsif cancelled?
        errors.add(:base, "Spørsmålet er avlyst.")
      elsif !locked?
        errors.add(:base, "Vent til fristen har gått ut før du publiserer fasiten.")
      elsif result_option&.question_id != id
        errors.add(:base, "Velg et svaralternativ fra dette spørsmålet.")
      end
    end
end
