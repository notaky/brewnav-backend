class ApplicationController < ActionController::API
  include ActionController::Cookies

  before_action :authenticate_anonymous_user!

  private

    def current_anonymous_user
      return @current_anonymous_user if defined?(@current_anonymous_user)

      token = cookies[:anonymous_token]
      @current_anonymous_user = AnonymousUser.find_by(token_digest: Digest::SHA256.hexdigest(token))
    end

    def anonymous_user_signed_in?
      current_anonymous_user.present?
    end

    def authenticate_anonymous_user!
      return if anonymous_user_signed_in?

      no_store
      render json: { error: "Unauthorized" }, status: :unauthorized
    end
end
