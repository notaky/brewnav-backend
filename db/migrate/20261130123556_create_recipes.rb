class CreateRecipes < ActiveRecord::Migration[8.1]
  def change
    create_table :recipes do |t|
      t.references :anonymous_user, null: true, foreign_key: { to_table: :anonymous_users, on_delete: :cascade }
      t.string :recipe_type, null: false
      t.string :name, null: false
      t.text :description, null: false
      t.integer :coffee_amount, null: false

      t.timestamps
    end

    add_check_constraint :recipes,
                         "coffee_amount >= 1",
                         name: "check_recipes_coffee_amount_positive"

    add_check_constraint :recipes,
                         "recipe_type IN ('system', 'user')",
                         name: "check_recipes_recipe_type_valid"

    add_check_constraint :recipes,
                         "(recipe_type = 'system' AND anonymous_user_id IS NULL) OR " \
                         "(recipe_type = 'user' AND anonymous_user_id IS NOT NULL)",
                         name: "check_recipes_anonymous_user_by_type"
  end
end
