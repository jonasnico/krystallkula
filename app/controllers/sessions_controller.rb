class SessionsController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]
  rate_limit to: 10, within: 3.minutes, only: :create, with: -> { redirect_to new_session_path, alert: "Prøv igjen om litt." }

  def new
  end

  def create
    if user = User.hosts.authenticate_by(params.permit(:email_address, :password))
      start_new_session_for user
      redirect_to after_authentication_url
    else
      redirect_to new_session_path, alert: "Feil e-post eller passord."
    end
  end

  def destroy
    player = !Current.user.host?
    terminate_session
    notice = "Kontakt verten for å få en ny lenke til profilen din." if player
    redirect_to new_session_path, notice: notice, status: :see_other
  end
end
