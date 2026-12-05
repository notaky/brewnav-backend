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
      recipe = Recipe.find_or_initialize_by(recipe_type: "system", name: attributes.fetch("name"))
      next if recipe.persisted? && !Rails.env.production?

      recipe.assign_attributes(
        description: attributes.fetch("description"),
        coffee_amount: attributes.fetch("coffee_amount"),
        preparation: attributes.fetch("preparation", ""),
      )

      remaining_steps = recipe.recipe_steps.index_by(&:step_number)
      attributes.fetch("steps").each.with_index(1) do |step, number|
        record = remaining_steps.delete(number) || recipe.recipe_steps.build(step_number: number)
        record.assign_attributes(
          duration: step.fetch("duration"),
          water_amount: step.fetch("water_amount"),
          memo: step["memo"],
        )
        record.save! if record.persisted? && record.changed?
      end
      recipe.recipe_steps.delete(*remaining_steps.values) if remaining_steps.any?
      recipe.save!
    end
  end
end
