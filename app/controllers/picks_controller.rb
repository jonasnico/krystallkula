class PicksController < ApplicationController
  def update
    question = Question.find(params[:question_id])
    option = question.answer_options.find(params.expect(pick: [ :answer_option_id ]).expect(:answer_option_id))

    pick = question.with_lock do
      question.picks.find_or_initialize_by(user: Current.user).tap do |record|
        record.update(answer_option: option)
      end
    end

    if pick.errors.empty?
      redirect_to question, notice: "Svaret ditt er lagret.", status: :see_other
    else
      redirect_to question, alert: pick.errors.full_messages.to_sentence, status: :see_other
    end
  end
end
