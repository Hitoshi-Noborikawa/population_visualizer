class CreateSurveyStatistics < ActiveRecord::Migration[8.0]
  def change
    create_table :survey_statistics do |t|
      t.references :survey, null: false, foreign_key: true
      t.references :item, null: false, foreign_key: true
      t.references :townblock_statistic, null: false, foreign_key: true
      t.integer :rank

      t.timestamps
    end
  end
end
