class Question < ApplicationRecord
  belongs_to :author, class_name: "User"
  belongs_to :result_option, class_name: "AnswerOption", optional: true
  has_many :answer_options, -> { order(:id) }, inverse_of: :question
  has_many :picks

  accepts_nested_attributes_for :answer_options, reject_if: :all_blank

  normalizes :title, :source_url, with: -> { _1.strip }

  validates :title, presence: { message: "Skriv inn et spørsmål." }
  validates :locks_at, comparison: { greater_than: -> { Time.current }, message: "Velg en frist i framtiden." }, on: :create
  validates :answer_options, length: { minimum: 2, message: "Legg inn minst to svaralternativer." }
  validate :valid_source
  validate :distinct_answer_options
  validate :valid_result, if: :will_save_change_to_result_option_id?

  def locked?
    locks_at <= Time.current
  end

  def resolved?
    result_option_id.present?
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
      labels = answer_options.map { |option| option.label.to_s.downcase }
      errors.add(:answer_options, "Svaralternativene må være ulike.") if labels.uniq.size != labels.size
    end

    def valid_result
      if result_option_id_in_database.present?
        errors.add(:base, "Fasiten er allerede publisert.")
      elsif !locked?
        errors.add(:base, "Vent til fristen har gått ut før du publiserer fasiten.")
      elsif result_option&.question_id != id
        errors.add(:base, "Velg et svaralternativ fra dette spørsmålet.")
      end
    end
end
