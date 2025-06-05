class Prefecture < ApplicationRecord
  has_many :cities, dependent: :destroy

  validates :code, :name, presence: true, uniqueness: true
end
