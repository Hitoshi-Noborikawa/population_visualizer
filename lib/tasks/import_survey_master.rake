require 'csv'

namespace :import do
  desc "Category／Survey／Item／Tag／SurveyTag のマスタを一括登録する"
  task survey_master: :environment do
    puts "=== import:survey_master 開始 ==="

    # ---------- Categories ----------
    categories = [
      { name: "国勢調査",      description: "人口や世帯に関する統計調査" },
      { name: "家計調査",      description: "消費支出に関する統計調査" },
      { name: "農業センサス",  description: "農業に関する統計調査" }
    ]

    categories.each do |attrs|
      Category.find_or_create_by!(name: attrs[:name]) do |c|
        c.description = attrs[:description]
      end
    end
    puts "→ Categories: #{Category.count} 件"

    # ---------- Surveys ----------
    country_category = Category.find_by(name: "国勢調査")
    family_finances = Category.find_by(name: "家計調査")

    surveys_data = [
      { title:       "令和2年 国勢調査 小地域集計", description: "町丁・字別の人口・世帯数を集計", category: country_category, active: true },
      { title:       "令和1年 国勢調査 小地域集計", description: "前回（令和1年）の町丁・字別統計", category: country_category, active: true },
      { title:       "令和2年 家計調査 都道府県別",   description: "都道府県別の家計支出データ",       category: family_finances, active: true },
      { title:       "令和1年 家計調査 都道府県別",   description: "前年の都道府県別家計データ",       category: family_finances, active: false }
    ]

    surveys_data.each do |attrs|
      Survey.find_or_create_by!(title: attrs[:title]) do |s|
        s.description = attrs[:description]
        s.category    = attrs[:category]
        s.active      = attrs[:active]
      end
    end
    puts "→ Surveys: #{Survey.count} 件"

    # ---------- Items （集計項目） ----------
    national_census_items = [
      { name: "総数",   data_column: "総数",   display_order: 1 },
      { name: "男",     data_column: "男",     display_order: 2 },
      { name: "女",     data_column: "女",     display_order: 3 },
      { name: "世帯数", data_column: "-",      display_order: 4 }
    ]

    national_census_items.each do |item_attrs|
      # 令和2年 国勢調査
      survey = Survey.find_by(title: "令和2年 国勢調査 小地域集計")
      Item.find_or_create_by!(survey: survey, name: item_attrs[:name]) do |i|
        i.data_column   = item_attrs[:data_column]
        i.display_order = item_attrs[:display_order]
      end

      # 令和1年 国勢調査
      survey_prev = Survey.find_by(title: "令和1年 国勢調査 小地域集計")
      Item.find_or_create_by!(survey: survey_prev, name: item_attrs[:name]) do |i|
        i.data_column   = item_attrs[:data_column]
        i.display_order = item_attrs[:display_order]
      end
    end

    national_census_items = [
      { name: "総支出額", data_column: "総支出",    display_order: 1 },
      { name: "食費",     data_column: "食費",      display_order: 2 },
      { name: "住居費",   data_column: "住居費",    display_order: 3 },
      { name: "光熱水費", data_column: "光熱水費",  display_order: 4 },
      { name: "その他",   data_column: "その他支出",display_order: 5 }
    ]

    national_census_items.each do |item_attrs|
      survey = Survey.find_by(title: "令和2年 家計調査 都道府県別")
      Item.find_or_create_by!(survey: survey, name: item_attrs[:name]) do |i|
        i.data_column   = item_attrs[:data_column]
        i.display_order = item_attrs[:display_order]
      end

      survey_prev = Survey.find_by(title: "令和1年 家計調査 都道府県別")
      Item.find_or_create_by!(survey: survey_prev, name: item_attrs[:name]) do |i|
        i.data_column   = item_attrs[:data_column]
        i.display_order = item_attrs[:display_order]
      end
    end
    puts "→ Items: #{Item.count} 件"

    # ---------- Tags ----------
    tags = %w[人口 地域別 年齢別 男女別 家計 支出 農業]
    tags.each do |tag_name|
      Tag.find_or_create_by!(name: tag_name)
    end
    puts "→ Tags: #{Tag.count} 件"

    # ---------- SurveyTags（中間テーブル） ----------
    # 国勢調査(令和2年) に「人口」「地域別」「男女別」を紐付け
    survey1 = Survey.find_by(title: "令和2年 国勢調査 小地域集計")
    %w[人口 地域別 男女別].each do |tname|
      tag = Tag.find_by(name: tname)
      SurveyTag.find_or_create_by!(survey: survey1, tag: tag)
    end

    # 国勢調査(令和1年) に「人口」「地域別」を紐付け
    survey2 = Survey.find_by(title: "令和1年 国勢調査 小地域集計")
    %w[人口 地域別].each do |tname|
      tag = Tag.find_by(name: tname)
      SurveyTag.find_or_create_by!(survey: survey2, tag: tag)
    end

    # 家計調査(令和2年) に「家計」「支出」を紐付け
    survey3 = Survey.find_by(title: "令和2年 家計調査 都道府県別")
    %w[家計 支出].each do |tname|
      tag = Tag.find_by(name: tname)
      SurveyTag.find_or_create_by!(survey: survey3, tag: tag)
    end

    # 家計調査(令和1年) に「家計」「支出」を紐付け
    survey4 = Survey.find_by(title: "令和1年 家計調査 都道府県別")
    %w[家計 支出].each do |tname|
      tag = Tag.find_by(name: tname)
      SurveyTag.find_or_create_by!(survey: survey4, tag: tag)
    end
    puts "→ SurveyTags: #{SurveyTag.count} 件"

    puts "=== import:survey_master 完了 ==="
  end
end
