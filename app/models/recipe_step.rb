class RecipeStep < ApplicationRecord
  belongs_to :recipe
  validates :duration, numericality: { only_integer: true, in: 1..2_147_483_647 }
  validates :water_amount, numericality: { only_integer: true, in: 0..2_147_483_647 }
end
