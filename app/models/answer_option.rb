class AnswerOption < ApplicationRecord
  belongs_to :question, inverse_of: :answer_options

  normalizes :label, with: -> { _1.strip }
  validates :label, presence: { message: "Skriv inn et svaralternativ." }
end
