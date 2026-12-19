class QuestionsController < ApplicationController
  def index
    @questions = Question.order(created_at: :desc)
  end

  def show
    @question = Question.find(params[:id])
    @pick = @question.picks.find_by(user: Current.user)
    @locked = @question.locked?
    @picks_by_option = @question.picks.includes(:user).group_by(&:answer_option_id) if @locked
  end

  def new
    @question = Question.new
    build_empty_options
  end

  def create
    @question = Question.new(
      params.expect(question: [ :title, :source_url, :locks_at, answer_options_attributes: [ [ :label ] ] ])
    )
    @question.author = Current.user

    if @question.save
      redirect_to @question, notice: "Spørsmålet er lagt ut.", status: :see_other
    else
      build_empty_options
      render :new, status: :unprocessable_content
    end
  end

  private
    def build_empty_options
      @question.answer_options.build while @question.answer_options.size < 3
    end
end
