class ResultsController < ApplicationController
  def create
    question = Question.where(author: Current.user).find(params[:question_id])
    saved = question.with_lock do
      option = question.answer_options.find(params.expect(result: [ :answer_option_id ]).expect(:answer_option_id))
      question.update(result_option: option)
    end

    if saved
      flash[:chime] = "award"
      redirect_to question, notice: "Fasiten er publisert.", status: :see_other
    else
      redirect_to question, alert: question.errors.full_messages.to_sentence, status: :see_other
    end
  end
end
