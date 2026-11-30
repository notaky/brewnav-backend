class ApplicationController < ActionController::API
  include ActionController::Cookies

  # HTTPメソッドが GET・HEAD・OPTIONSの場合はスキップする。
  before_action :require_ajax_header, unless: -> { request.get? || request.head? || request.options? }
  before_action :authenticate_anonymous_user!

  private

    # ブラウザのフォームから送れないヘッダーを必須にして、意図しない更新リクエストを防ぐ。API は同一オリジンで提供する。
    def require_ajax_header
      head :forbidden unless request.headers["X-Requested-With"] == "XMLHttpRequest"
    end

    def current_anonymous_user
      return @current_anonymous_user if defined?(@current_anonymous_user)

      token = cookies[:anonymous_token]
      @current_anonymous_user = 
        if token.present?
          AnonymousUser.find_by(token_digest: Digest::SHA256.hexdigest(token))
        end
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
