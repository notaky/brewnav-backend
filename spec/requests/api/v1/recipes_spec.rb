require "rails_helper"

RSpec.describe "Api::V1::Recipes", type: :request do
  let(:headers) { { "X-Requested-With" => "XMLHttpRequest" } }
  let(:attributes) do
    { name: "朝の一杯", description: "浅煎り", preparation: "フィルターをすすぐ", coffee_amount: 15,
      steps: [{ duration: 30, water_amount: 40, memo: "蒸らし" }, { duration: 40, water_amount: 150 }] }
  end

  before { post api_v1_anonymous_user_path, headers: headers }

  def create_recipe
    post api_v1_recipes_path, params: { recipe: attributes }, headers: headers, as: :json
    expect(response).to have_http_status(:created)
    response.parsed_body.fetch("id")
  end

  it "工程を順番どおりに保存し、一覧・詳細から参照できる" do
    id = create_recipe
    get api_v1_recipes_path
    expect(response.parsed_body.pluck("id")).to eq([id])
    get api_v1_recipe_path(id)
    expect(response.parsed_body.fetch("preparation")).to eq("フィルターをすすぐ")
    expect(response.parsed_body.fetch("steps").pluck("step_number", "water_amount")).to eq([[1, 40], [2, 150]])
  end

  it "編集で工程を置き換え、削除時は工程も削除する" do
    id = create_recipe
    patch api_v1_recipe_path(id), params: { recipe: { name: "変更", steps: [{ duration: 20, water_amount: 0 }] } }, headers: headers, as: :json
    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.fetch("name")).to eq("変更")
    expect(response.parsed_body.fetch("steps").pluck("duration")).to eq([20])
    delete api_v1_recipe_path(id), headers: headers
    expect(response).to have_http_status(:no_content)
    expect(RecipeStep.exists?(recipe_id: id)).to be(false)
    get api_v1_recipe_path(id)
    expect(response).to have_http_status(:not_found)
  end

  it "不正な工程を含む編集はレシピと全工程を元のままにする" do
    id = create_recipe
    patch api_v1_recipe_path(id), params: { recipe: { name: "変更", steps: [{ duration: 0, water_amount: 0 }] } }, headers: headers, as: :json
    expect(response).to have_http_status(:unprocessable_content)
    expect(Recipe.find(id).name).to eq("朝の一杯")
    expect(Recipe.find(id).recipe_steps.pluck(:duration)).to eq([30, 40])
  end

  it "別ユーザーのレシピを一覧・詳細・更新・削除から隔離する" do
    id = create_recipe
    reset!
    post api_v1_anonymous_user_path, headers: headers
    expect(response).to have_http_status(:created)
    get api_v1_recipes_path
    expect(response.parsed_body).to be_empty
    get api_v1_recipe_path(id)
    expect(response).to have_http_status(:not_found)
    patch api_v1_recipe_path(id), params: { recipe: { name: "変更" } }, headers: headers, as: :json
    expect(response).to have_http_status(:not_found)
    delete api_v1_recipe_path(id), headers: headers
    expect(response).to have_http_status(:not_found)
  end

  it "標準レシピは閲覧だけできる" do
    recipe = Recipe.new(attributes.except(:steps).merge(recipe_type: "system"))
    recipe.recipe_steps.build(duration: 30, water_amount: 40, step_number: 1)
    recipe.save!
    get api_v1_recipe_path(recipe)
    expect(response).to have_http_status(:ok)
    patch api_v1_recipe_path(recipe), params: { recipe: { name: "変更" } }, headers: headers, as: :json
    expect(response).to have_http_status(:not_found)
    delete api_v1_recipe_path(recipe), headers: headers
    expect(response).to have_http_status(:not_found)
  end
end
