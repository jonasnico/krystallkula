module Questions
  class CancellationsController < ApplicationController
    before_action :require_host, :set_question
    before_action :require_cancellable_question, only: :new

    def new
    end

    def create
      saved = @question.with_lock do
        return redirect_uncancellable_question unless @question.cancellable?

        reason = params.expect(question: [ :cancellation_reason ])[:cancellation_reason]
        @question.update(cancelled_at: Time.current, cancellation_reason: reason)
      end

      if saved
        redirect_to @question, notice: "Spørsmålet er avlyst.", status: :see_other
      else
        render :new, status: :unprocessable_content
      end
    end

    private
      def set_question
        @question = Question.find(params[:question_id])
      end

      def require_cancellable_question
        redirect_uncancellable_question unless @question.cancellable?
      end

      def redirect_uncancellable_question
        redirect_to @question, alert: "Spørsmålet kan ikke avlyses.", status: :see_other
      end
  end
end
