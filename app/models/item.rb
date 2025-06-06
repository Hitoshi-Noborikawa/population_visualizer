class Item < ApplicationRecord
  belongs_to :survey

  # TODO: DBで複合ユニークにする
  validates :name, presence: true, uniqueness: { scope: :survey_id }
  validates :data_column, presence: true
  validates :survey_id, presence: true
end
