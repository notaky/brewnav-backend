class CreateRecipeSteps < ActiveRecord::Migration[8.1]
  def change
    create_table :recipe_steps do |t|
      t.references :recipe, null: false, foreign_key: { on_delete: :cascade }
      t.integer :step_number, null: false
      t.integer :duration, null: false
      t.integer :water_amount, null: false
      t.string :memo

      t.timestamps
    end

    add_index :recipe_steps,
              [:recipe_id, :step_number],
              unique: true,
              name: "index_recipe_steps_on_recipe_id_and_step_number"

    add_check_constraint :recipe_steps,
                         "step_number >= 1",
                         name: "check_recipe_steps_step_number_positive"

    add_check_constraint :recipe_steps,
                         "duration >= 1",
                         name: "check_recipe_steps_duration_non_negative"

    add_check_constraint :recipe_steps,
                         "water_amount >= 0",
                         name: "check_recipe_steps_water_amount_non_negative"
  end
end