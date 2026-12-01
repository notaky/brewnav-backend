class Recipe < ApplicationRecord
  belongs_to :anonymous_user, optional: true
  has_many :recipe_steps, -> { order(:step_number) }, inverse_of: :recipe, dependent: :delete_all

  validates :name, :description, presence: true
  validates :coffee_amount, numericality: { only_integer: true, in: 1..2_147_483_647 }
  validates :recipe_steps, presence: true

  scope :visible_to, ->(user) { where(recipe_type: "system").or(where(anonymous_user: user)) }
end
