namespace :import do
  desc "Survey と TownblockStatistic をサンプル的に紐付ける"
  task survey_stats_sample: :environment do
    puts "=== import:survey_stats_sample 開始 ==="

    # （例）Survey「令和2年 国勢調査 小地域集計」の Item に含まれる各列を取得
    survey = Survey.find_by(title: "令和2年 国勢調査 小地域集計")
    unless survey
      puts "ERROR: 該当する Survey が見つかりません。import:survey_master を先に実行してください。"
      exit 1
    end

    # たとえば「総数」アイテムの data_column は "総数" なので、
    # townblock_statistics テーブルの population と紐づけたい場合を考える
    item_total = survey.items.find_by(name: "総数")
    unless item_total
      puts "ERROR: 該当する Item（総数）が見つかりません。"
      exit 1
    end

    # ここでは例として「TownblockStatistic の中から総数=2000～3000 のものをランダムサンプリングして、
    # SurveyStatistic という中間テーブル(別途用意が必要)に登録する」想定。
    #
    # もし中間テーブルを用意していなければ、サンプルとしては
    # survey_id, item_id, townblock_statistic_id を持つ model を作っておいてもよい。
    #
    # たとえば事前に以下のようなモデルを用意しておくとします。
    #  rails generate model SurveyStatistic survey:references item:references townblock_statistic:references rank:integer
    #
    # そしてマイグレーションを実行してから、サンプルタスクを実装します。

    # 例：ランダムに100件だけ抽出して、新規登録する
    candidates = TownblockStatistic.where(year: 2020, sex: 'T').where(population: 2_000..3_000).pluck(:id)
    sample_ids = candidates.sample(100)

    sample_ids.each_with_index do |stat_id, idx|
      SurveyStatistic.create!(
        survey: survey,
        item:   item_total,
        townblock_statistic_id: stat_id,
        rank:   idx + 1
      )
    end

    puts "→ SurveyStatistic: #{SurveyStatistic.count} 件サンプル登録完了"
  end
end
