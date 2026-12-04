files = case Rails.env
        when "development"
          %w[development_recipes.yml]
        when "production"
          %w[production_recipes.yml]
        else
          []
        end

Recipe.transaction do
  files.each do |file|
    recipes = YAML.safe_load_file(Rails.root.join("db/seeds", file))
    recipes.each do |attributes|
      Recipe.find_or_create_by!(recipe_type: "system", name: attributes.fetch("name")) do |recipe|
        recipe.assign_attributes(attributes.except("name", "steps"))
        attributes.fetch("steps").each.with_index(1) do |step, number|
          recipe.recipe_steps.build(step.merge("step_number" => number))
        end
      end
    end
  end
end
