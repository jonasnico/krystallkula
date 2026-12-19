class PicksController < ApplicationController
  RECEIPT_REPLIES = [
    "Skjebnen leser beskjeden etter lunsj.",
    "Arkivert under «Det var det jeg sa».",
    "Kopi er sendt til avdeling for fornemmelser."
  ].freeze

  def update
    question = Question.find(params[:question_id])
    pick_params = params.expect(pick: %i[answer_option_id question_revision])
    pick = question.with_lock do
      question.picks.find_or_initialize_by(user: Current.user).tap do |record|
        if (reason = question.answer_unavailable_reason)
          record.errors.add(:base, reason)
        elsif pick_params[:question_revision] != question.revision.to_s
          record.errors.add(:base, "Spørsmålet er endret. Les det på nytt før du svarer.")
        else
          record.update(answer_option: question.answer_options.find(pick_params.expect(:answer_option_id)))
        end
      end
    end

    if pick.errors.empty?
      flash[:chime] = "saved"
      redirect_to question, notice: "Du spådde: #{pick.answer_option.label}. #{RECEIPT_REPLIES.sample}", status: :see_other
    else
      redirect_to question, alert: pick.errors.full_messages.to_sentence, status: :see_other
    end
  end
end
