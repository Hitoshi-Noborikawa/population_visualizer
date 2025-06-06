class SurveyStatistic < ApplicationRecord
  belongs_to :survey
  belongs_to :item
  belongs_to :townblock_statistic
end
