class CreateTownblocks < ActiveRecord::Migration[8.0]
  def change
    create_table :townblocks do |t|
      t.string :code
      t.string :name
      t.references :city, null: false, foreign_key: true

      t.timestamps
    end
    add_index :townblocks, :code
  end
end
