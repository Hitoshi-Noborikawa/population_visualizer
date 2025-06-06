class CreateTownblockStatistics < ActiveRecord::Migration[8.0]
  def change
    create_table :townblock_statistics do |t|
      t.references :townblock, null: false, foreign_key: true
      t.integer :year
      t.string :sex
      t.string :age_group
      t.integer :population
      t.integer :households

      t.timestamps
    end
  end
end
