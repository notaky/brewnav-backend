# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_01_075009) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "anonymous_users", force: :cascade do |t|
    t.string "token_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["token_digest"], name: "index_anonymous_users_on_token_digest", unique: true
    t.check_constraint "token_digest::text <> ''::text", name: "token_check"
  end

  create_table "recipe_steps", force: :cascade do |t|
    t.bigint "recipe_id", null: false
    t.integer "step_number", null: false
    t.integer "duration", null: false
    t.integer "water_amount", null: false
    t.string "memo"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["recipe_id", "step_number"], name: "index_recipe_steps_on_recipe_id_and_step_number", unique: true
    t.index ["recipe_id"], name: "index_recipe_steps_on_recipe_id"
    t.check_constraint "duration >= 1", name: "check_recipe_steps_duration_non_negative"
    t.check_constraint "step_number >= 1", name: "check_recipe_steps_step_number_positive"
    t.check_constraint "water_amount >= 0", name: "check_recipe_steps_water_amount_non_negative"
  end

  create_table "recipes", force: :cascade do |t|
    t.bigint "anonymous_user_id"
    t.string "recipe_type", null: false
    t.string "name", null: false
    t.text "description", null: false
    t.integer "coffee_amount", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "preparation", default: "", null: false
    t.index ["anonymous_user_id"], name: "index_recipes_on_anonymous_user_id"
    t.check_constraint "coffee_amount >= 1", name: "check_recipes_coffee_amount_positive"
    t.check_constraint "recipe_type::text = 'system'::text AND anonymous_user_id IS NULL OR recipe_type::text = 'user'::text AND anonymous_user_id IS NOT NULL", name: "check_recipes_anonymous_user_by_type"
    t.check_constraint "recipe_type::text = ANY (ARRAY['system'::character varying, 'user'::character varying]::text[])", name: "check_recipes_recipe_type_valid"
  end

  add_foreign_key "recipe_steps", "recipes", on_delete: :cascade
  add_foreign_key "recipes", "anonymous_users", on_delete: :cascade
end
