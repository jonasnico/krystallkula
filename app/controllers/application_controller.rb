class ApplicationController < ActionController::Base
  include Authentication
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private
    def require_host
      head :forbidden unless Current.user.host?
    end

    def protect_invitation_link
      no_store
      response.set_header("Referrer-Policy", "no-referrer")
    end
end
