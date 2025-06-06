class SurveyTag < ApplicationRecord
  belongs_to :survey
  belongs_to :tag

  # TODO: DBで複合uniqueにする
  validates :tag_id, uniqueness: { scope: :survey_id }
end
