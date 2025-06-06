class TownblockStatisticsController < ApplicationController
  before_action :set_survey_and_item, only: [:index]

  def index
    # TODO: 検索と絞り込みゴチャつきすぎ。なんとかしよう
    # survey用
    @survey = Survey.find_by(id: params[:survey_id]) if params[:survey_id].present?
    @item   = @survey.items.find_by(id: params[:item_id]) if @survey && params[:item_id].present?

    # 人口用
    @year      = params[:year]
    @pref_code = params[:prefecture_code]
    @city_code = params[:city_code]
    @sex       = params[:sex]
    @age_group = params[:age_group]

    @prefectures = Prefecture.order(:code)
    @cities = if @pref_code.present?
                City.where(prefecture: Prefecture.find_by(code: @pref_code)).order(:code)
              else
                []
              end

    stats = TownblockStatistic.joins(townblock: { city: :prefecture })

    # survey用
    if @item
      case @item.name
      when "総数"
        stats = stats.where(sex: 'T')
      when "男"
        stats = stats.where(sex: 'M')
      when "女"
        stats = stats.where(sex: 'F')
      end
      stats = stats.where(year: @year) if @year.present?
    else
      stats = stats.where(year: @year) if @year.present?
    end

    stats = stats.where(year: @year) if @year.present?
    stats = stats.where(prefectures: { code: @pref_code }) if @pref_code.present?
    stats = stats.where(cities: { code: @city_code })     if @city_code.present?
    stats = stats.where(sex: @sex)                        if @sex.present? && @item.nil?
    stats = stats.where(age_group: @age_group)            if @age_group.present?

    @townblock_statistics = stats
                            .select("townblock_statistics.*, townblocks.name AS townblock_name, cities.name AS city_name, prefectures.name AS prefecture_name")
                            .order(population: :desc)
                            .page(params[:page])
                            .per(1000)
  end

  def show
    @statistic = TownblockStatistic.find(params[:id])
  end

  private

  def set_survey_and_item
    @survey = Survey.find_by(id: params[:survey_id]) if params[:survey_id].present?
    @item   = @survey.items.find_by(id: params[:item_id]) if @survey && params[:item_id].present?
  end
end
