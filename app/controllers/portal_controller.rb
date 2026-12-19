class PortalController < ApplicationController
  allow_unauthenticated_access only: :show
  layout "portal"

  def show
  end
end
