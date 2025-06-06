class SavedView < ApplicationRecord
  validates :name,    presence: true, uniqueness: true
  validates :filters, presence: true

  scope :default_order, -> { order(created_at: :desc) }

  # NOTE: 検索結果をjsonで格納しているため
  def parsed_filters
    JSON.parse(filters) rescue {}
  end
end
