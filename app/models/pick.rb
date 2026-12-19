class Pick < ApplicationRecord
  belongs_to :user
  belongs_to :question
  belongs_to :answer_option

  validate :question_is_open
  validate :answer_option_matches_question

  private
    def question_is_open
      reason = question&.answer_unavailable_reason
      errors.add(:base, reason) if reason
    end

    def answer_option_matches_question
      if answer_option && answer_option.question_id != question_id
        errors.add(:base, "Velg et svaralternativ fra dette spørsmålet.")
      end
    end
end
