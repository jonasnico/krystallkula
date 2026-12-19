class ResultsController < ApplicationController
  def create
    question = Question.where(author: Current.user).find(params[:question_id])
    option = question.answer_options.find(params.expect(result: [ :answer_option_id ]).expect(:answer_option_id))

    if question.with_lock { question.update(result_option: option) }
      redirect_to question, notice: "Fasiten er publisert.", status: :see_other
    else
      redirect_to question, alert: question.errors.full_messages.to_sentence, status: :see_other
    end
  end
end
