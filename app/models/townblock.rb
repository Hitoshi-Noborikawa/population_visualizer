class Townblock < ApplicationRecord
  belongs_to :city
  has_many   :townblock_statistics, dependent: :destroy

  validates :code, :name, presence: true, uniqueness: true
end
