class AnonymousUser < ApplicationRecord
  has_many :recipes, dependent: :delete_all

  def self.from_token(token)
    return if token.blank?

    find_by(token_digest: Digest::SHA256.hexdigest(token))
  end
end
