class TownblockStatistic < ApplicationRecord
  belongs_to :townblock

  validates :year, :sex, :age_group, :population, :households, presence: true
end
