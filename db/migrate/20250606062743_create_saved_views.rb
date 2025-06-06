class CreateSavedViews < ActiveRecord::Migration[8.0]
  def change
    create_table :saved_views do |t|
      t.string :name
      t.text :filters

      t.timestamps
    end

    add_index :saved_views, :name, unique: true
  end
end
