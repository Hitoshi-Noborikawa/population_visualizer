class Survey < ApplicationRecord
  belongs_to :category
  has_many :items, dependent: :destroy
  has_many :survey_tags, dependent: :destroy
  has_many :tags, through: :survey_tags

  validates :title, presence: true, uniqueness: true
end
