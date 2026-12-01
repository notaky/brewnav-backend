class Api::V1::RecipesController < ApplicationController
  before_action :no_store
  rescue_from ActiveRecord::RecordNotFound do
    render json: { error: "レシピが見つかりません。" }, status: :not_found
  end
  rescue_from ActiveRecord::RecordInvalid do
    render json: { error: "レシピ名、説明、粉量、各工程の時間と注湯量を確認してください。" }, status: :unprocessable_content
  end

  def index
    render json: Recipe.visible_to(current_anonymous_user).order(:id).as_json(only: [:id, :name, :recipe_type])
  end

  def show
    render json: recipe_json(Recipe.visible_to(current_anonymous_user).find(params[:id]))
  end

  def create
    recipe = current_anonymous_user.recipes.build(recipe_type: "user")
    Recipe.transaction { save_recipe!(recipe) }
    render json: recipe_json(recipe), status: :created
  end

  def update
    recipe = current_anonymous_user.recipes.find(params[:id])
    recipe.with_lock { save_recipe!(recipe) }
    render json: recipe_json(recipe)
  end

  def destroy
    current_anonymous_user.recipes.find(params[:id]).destroy!
    head :no_content
  end

  private

    def save_recipe!(recipe)
      input = params.expect(recipe: [:name, :description, :coffee_amount, :preparation, { steps: [[:duration, :water_amount, :memo]] }])
      recipe.assign_attributes(input.except(:steps))
      if params[:recipe].has_key?(:steps)
        steps = input[:steps]
        # 元の配列の数と、取り出せた工程の数が一致しないときは例外発生。
        raise ActionController::BadRequest unless steps.is_a?(Array) && steps.size == params[:recipe][:steps].size

        # レシピが既にDB保存済みであれば工程を一度削除、新しい工程で組み直す。
        recipe.recipe_steps.delete_all if recipe.persisted?
        steps.each_with_index {|step, i| recipe.recipe_steps.build(step.merge(step_number: i + 1)) }
      end
      recipe.save!
    end

    def recipe_json(recipe)
      recipe.as_json(only: [:id, :name, :description, :coffee_amount, :preparation, :recipe_type]).merge(
        steps: recipe.recipe_steps.as_json(only: [:step_number, :duration, :water_amount, :memo]),
      )
    end
end
