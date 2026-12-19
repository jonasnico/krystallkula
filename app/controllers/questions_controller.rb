class QuestionsController < ApplicationController
  before_action :require_host, :set_question, only: %i[edit update confirm_deletion destroy]
  before_action :require_editable_question, only: %i[edit confirm_deletion]

  def index
    @questions = Question.where(archived_at: nil).order(created_at: :desc)
  end

  def show
    @question = Question.includes(:answer_options, :result_option).find(params[:id])
    @pick = @question.picks.includes(:answer_option).find_by(user: Current.user)
    @locked = @question.locked?
    @picks_by_option = @question.picks.includes(:user).group_by(&:answer_option_id) if @locked
    @has_picks = @pick.present? || @question.picks.exists? if Current.user.host? && !@question.cancelled? && !@question.resolved? && !@locked
  end

  def new
    @question = Question.new
    build_empty_options
  end

  def create
    @question = Question.new(question_params)
    @question.author = Current.user

    if @question.save
      redirect_to @question, notice: "Spørsmålet er lagt ut.", status: :see_other
    else
      build_empty_options
      render :new, status: :unprocessable_content
    end
  end

  def edit
    build_empty_options
  end

  def update
    saved = @question.with_lock do
      return redirect_uneditable_question unless @question.editable?

      @question.update(question_params(editing: true).merge(revision: @question.revision + 1))
    end

    if saved
      redirect_to @question, notice: "Spørsmålet er oppdatert.", status: :see_other
    else
      build_empty_options
      render :edit, status: :unprocessable_content
    end
  end

  def confirm_deletion
  end

  def destroy
    deleted = @question.with_lock { @question.editable? && @question.destroy! }

    if deleted
      redirect_to spaatelefonen_path, notice: "Spørsmålet er slettet.", status: :see_other
    else
      redirect_uneditable_question
    end
  end

  private
    def set_question
      @question = Question.find(params[:id])
    end

    def require_editable_question
      redirect_uneditable_question unless @question.editable?
    end

    def redirect_uneditable_question
      redirect_to @question, alert: "Spørsmålet kan bare endres eller slettes før fristen og før noen har svart.", status: :see_other
    end

    def question_params(editing: false)
      option_fields = editing ? %i[id label _destroy] : %i[label]
      params.expect(question: [ :title, :source_url, :result_rule, :locks_at, answer_options_attributes: [ option_fields ] ])
    end

    def build_empty_options
      @question.answer_options.build while @question.answer_options.size < 3
    end
end
