class CreateItems < ActiveRecord::Migration[8.0]
  def change
    create_table :items do |t|
      t.references :survey, null: false, foreign_key: true
      t.string :name
      t.string :data_column
      t.integer :display_order

      t.timestamps
    end
    add_index :items, :name
  end
end
