class InvitationLinksController < ApplicationController
  before_action :require_host
  before_action :protect_invitation_link

  def index
    @invitations = Invitation.active.includes(:user).order(created_at: :desc)
    @players = User.players.order(:nickname_key)
  end

  def create
    player = User.players.find(params.expect(:user_id)) if params.key?(:user_id)

    Invitation.transaction do
      Invitation.active.where(user: player).update_all(revoked_at: Time.current)
      Invitation.create!(user: player, expires_at: player ? 30.minutes.from_now : 1.week.from_now)
    end

    redirect_to invitation_links_path, notice: "Lenka er klar til å deles.", status: :see_other
  end

  def destroy
    Invitation.find(params[:id]).update!(revoked_at: Time.current)
    redirect_to invitation_links_path, notice: "Lenka er stengt.", status: :see_other
  end

  private
    def require_host
      head :forbidden unless Current.user.host?
    end
end
