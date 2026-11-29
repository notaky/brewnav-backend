class Api::V1::AnonymousUsersController < ApplicationController
  def create
    token = SecureRandom.urlsafe_base64(32)
    AnonymousUser.create!(
      anonymous_digest: Digest::SHA256.hexdigest(token),
    )
    render json: { anonymous_token: token }, status: :created
  end
end
