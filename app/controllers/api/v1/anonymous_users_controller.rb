class Api::V1::AnonymousUsersController < ApplicationController
  def create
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
