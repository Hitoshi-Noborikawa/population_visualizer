class Tag < ApplicationRecord
  has_many :survey_tags, dependent: :destroy
  has_many :surveys, through: :survey_tags

  validates :name, presence: true, uniqueness: true
end
