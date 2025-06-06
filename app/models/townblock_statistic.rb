class TownblockStatistic < ApplicationRecord
  belongs_to :townblock
  has_many :comments, as: :commentable, dependent: :destroy

  validates :year, :sex, :age_group, :population, :households, presence: true
end
