require "rails_helper"

RSpec.describe "Api::V1::AnonymousUsers", type: :request do
  let(:headers) { { "X-Requested-With" => "XMLHttpRequest" } }

  it "初回は Cookie を発行し、再訪時は同じ匿名ユーザーを使う" do
    expect { post api_v1_anonymous_user_path, headers: headers }.to change { AnonymousUser.count }.by(1)
    expect(response).to have_http_status(:created)
    expect(response.body).to be_empty
    expect(response.headers["Cache-Control"]).to include("no-store")
    expect(response.headers["Set-Cookie"]).to match(/httponly/i)
    token = cookies[:anonymous_token]
    expect(AnonymousUser.exists?(token_digest: Digest::SHA256.hexdigest(token))).to be(true)

    expect { post api_v1_anonymous_user_path, headers: headers }.not_to change { AnonymousUser.count }
    expect(response).to have_http_status(:no_content)
    expect(cookies[:anonymous_token]).to eq(token)
  end

  it "既存の有効な Cookie も引き続き使える" do
    owner = AnonymousUser.create!(token_digest: Digest::SHA256.hexdigest("existing-token"))
    cookies[:anonymous_token] = "existing-token"
    other = AnonymousUser.create!(token_digest: Digest::SHA256.hexdigest("another-token"))
    get api_v1_anonymous_user_path, params: { id: other.id }
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body).to eq("id" => owner.id)
  end

  it "Cookie がない場合と無効な場合は未認証になり、初期化時に復帰できる" do
    get api_v1_anonymous_user_path
    expect(response).to have_http_status(:unauthorized)
    cookies[:anonymous_token] = "unknown"
    get api_v1_anonymous_user_path
    expect(response).to have_http_status(:unauthorized)

    post api_v1_anonymous_user_path, headers: headers
    expect(response).to have_http_status(:created)
    get api_v1_anonymous_user_path
    expect(response).to have_http_status(:ok)
  end

  it "専用ヘッダーのない書き込みではユーザーを作らない" do
    expect { post api_v1_anonymous_user_path }.not_to change { AnonymousUser.count }
    expect(response).to have_http_status(:forbidden)
  end
end
