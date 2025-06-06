# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2025_06_05_170524) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "cities", force: :cascade do |t|
    t.string "code"
    t.string "name"
    t.bigint "prefecture_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_cities_on_code"
    t.index ["prefecture_id"], name: "index_cities_on_prefecture_id"
  end

  create_table "prefectures", force: :cascade do |t|
    t.string "code"
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_prefectures_on_code"
  end

  create_table "townblock_statistics", force: :cascade do |t|
    t.bigint "townblock_id", null: false
    t.integer "year"
    t.string "sex"
    t.string "age_group"
    t.integer "population"
    t.integer "households"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["townblock_id", "year", "sex"], name: "index_tbs_on_townblock_year_sex", unique: true
    t.index ["townblock_id"], name: "index_townblock_statistics_on_townblock_id"
  end

  create_table "townblocks", force: :cascade do |t|
    t.string "code"
    t.string "name"
    t.bigint "city_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["city_id"], name: "index_townblocks_on_city_id"
    t.index ["code"], name: "index_townblocks_on_code"
  end

  add_foreign_key "cities", "prefectures"
  add_foreign_key "townblock_statistics", "townblocks"
  add_foreign_key "townblocks", "cities"
end
