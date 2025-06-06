class Comment < ApplicationRecord
  belongs_to :commentable, polymorphic: true

  validates :content, presence: true

  scope :default_order, -> { order(created_at: :desc) }

  def commenter_name
    name.present? ? name : "匿名"
  end
end
