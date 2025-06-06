class AddUniqueIndexToTownblockStatistics < ActiveRecord::Migration[8.0]
  def change
    add_index :townblock_statistics,
              [:townblock_id, :year, :sex],
              unique: true,
              name: "index_tbs_on_townblock_year_sex"
  end
end
