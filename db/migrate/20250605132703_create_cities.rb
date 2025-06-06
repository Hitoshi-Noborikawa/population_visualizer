class CreateCities < ActiveRecord::Migration[8.0]
  def change
    create_table :cities do |t|
      t.string :code
      t.string :name
      t.references :prefecture, null: false, foreign_key: true

      t.timestamps
    end
    add_index :cities, :code
  end
end
