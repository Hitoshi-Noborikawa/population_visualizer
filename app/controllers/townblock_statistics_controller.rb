class TownblockStatisticsController < ApplicationController
  def index
    # 必要に応じてフィルタ用パラメータを受け取る
    @year      = params[:year]
    @pref_code = params[:prefecture_code]
    @city_code = params[:city_code]
    @sex       = params[:sex]
    @age_group = params[:age_group]

    # フィルタリング用マスタ一覧を取得
    @prefectures = Prefecture.order(:code)
    @cities = if @pref_code.present?
                City.where(prefecture: Prefecture.find_by(code: @pref_code)).order(:code)
              else
                []
              end

    # 基本クエリ
    stats = TownblockStatistic.joins(townblock: { city: :prefecture })

    stats = stats.where(year: @year) if @year.present?
    stats = stats.where(prefectures: { code: @pref_code }) if @pref_code.present?
    stats = stats.where(cities: { code: @city_code })     if @city_code.present?
    stats = stats.where(sex: @sex)                        if @sex.present?
    stats = stats.where(age_group: @age_group)            if @age_group.present?

    @townblock_statistics = stats
                            .select("townblock_statistics.*, townblocks.name AS townblock_name, cities.name AS city_name, prefectures.name AS prefecture_name")
                            .order(population: :desc)
                            .limit(1000)  # とりあえず最大1,000件だけ表示（ページネーション未実装の場合）
  end

  def show
    @stat = TownblockStatistic.find(params[:id])
  end
end
