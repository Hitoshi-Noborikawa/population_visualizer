class CreateSurveys < ActiveRecord::Migration[8.0]
  def change
    create_table :surveys do |t|
      t.string :title
      t.text :description
      t.references :category, null: false, foreign_key: true
      t.boolean :active

      t.timestamps
    end
    add_index :surveys, :title
  end
end
