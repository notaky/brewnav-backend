class Api::V1::AnonymousUsersController < ApplicationController
  skip_before_action :authenticate_anonymous_user!, only: :create
  before_action :no_store

  def show
    render json: { id: current_anonymous_user.id }
  end

  def create
    return head :no_content if anonymous_user_signed_in?

    token = SecureRandom.urlsafe_base64(32)
    AnonymousUser.create!(token_digest: Digest::SHA256.hexdigest(token))
    cookies[:anonymous_token] = {
      value: token,
      httponly: true,
      secure: Rails.env.production?,
      same_site: :lax,
      path: "/",
      expires: 1.year.from_now,
    }
    head :created
  end
end
