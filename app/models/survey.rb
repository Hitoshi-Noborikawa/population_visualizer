class Survey < ApplicationRecord
  belongs_to :category
  has_many :items, dependent: :destroy
  has_many :survey_tags, dependent: :destroy
  has_many :tags, through: :survey_tags
  has_many :comments, as: :commentable, dependent: :destroy

  validates :title, presence: true, uniqueness: true
end
