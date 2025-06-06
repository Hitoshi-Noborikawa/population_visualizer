class CreatePrefectures < ActiveRecord::Migration[8.0]
  def change
    create_table :prefectures do |t|
      t.string :code
      t.string :name

      t.timestamps
    end
    add_index :prefectures, :code
  end
end
