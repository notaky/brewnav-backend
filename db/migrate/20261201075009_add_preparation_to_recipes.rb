class AddPreparationToRecipes < ActiveRecord::Migration[8.1]
  def change
    add_column :recipes, :preparation, :text, null: false, default: ""
  end
end
