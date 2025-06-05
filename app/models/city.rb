class City < ApplicationRecord
  belongs_to :prefecture
  has_many   :townblocks, dependent: :destroy

  validates :code, :name, presence: true, uniqueness: true
end
