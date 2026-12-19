class InvitationLinksController < ApplicationController
  before_action :require_host
  before_action :protect_invitation_link

  def index
    @invitations = Invitation.active.includes(:user).order(created_at: :desc)
    @players = User.players.order(:nickname_key)
  end

  def create
    player = User.players.find(params.expect(:user_id)) if params.key?(:user_id)
    Invitation.issue!(user: player)

    redirect_to invitation_links_path, notice: "Lenka er klar til å deles.", status: :see_other
  end

  def destroy
    Invitation.find(params[:id]).update!(revoked_at: Time.current)
    redirect_to invitation_links_path, notice: "Lenka er stengt.", status: :see_other
  end
end
