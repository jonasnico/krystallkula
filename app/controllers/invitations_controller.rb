class InvitationsController < ApplicationController
  allow_unauthenticated_access
  before_action :protect_invitation_link
  before_action :skip_for_signed_in_user
  before_action :load_invitation
  rate_limit to: 30, within: 5.minutes, only: :create

  def show
    @player = User.new
  end

  def create
    @invitation.with_lock do
      if !@invitation.active?
        render :unavailable, status: :not_found
      elsif @invitation.user
        player = @invitation.user
        @invitation.update!(used_at: Time.current)
        player.sessions.delete_all
        sign_in_player(player)
      else
        @player = User.new(params.expect(user: [ :nickname ]))

        if @player.save
          sign_in_player(@player)
        else
          render :show, status: :unprocessable_content
        end
      end
    end
  end

  private
    def skip_for_signed_in_user
      redirect_to spaatelefonen_path, status: :see_other if authenticated?
    end

    def load_invitation
      @token = params.permit(:token)[:token]
      @invitation = Invitation.find_signed(@token, purpose: :invitation)
      render :unavailable, status: :not_found unless @invitation&.active?
    end

    def sign_in_player(player)
      start_new_session_for player
      redirect_to spaatelefonen_path, status: :see_other
    end
end
