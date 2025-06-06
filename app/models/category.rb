class Category < ApplicationRecord
  # TODO: survey消したらカテゴリーが消えるの微妙だな
  has_many :surveys, dependent: :destroy

  validates :name, presence: true, uniqueness: true
end
