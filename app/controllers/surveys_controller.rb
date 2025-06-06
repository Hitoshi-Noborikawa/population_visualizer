class SurveysController < ApplicationController
  def index
    @categories = Category.order(:name)

    @surveys = Survey.order(:title).includes(:category, :tags)
    @surveys = @surveys.where(category_id: params[:category_id])   if params[:category_id].present?
    @surveys = @surveys.joins(:survey_tags).where(survey_tags: { tag_id: params[:tag_id] })  if params[:tag_id].present?
    if params[:q].present?
      kw = "%#{params[:q]}%"
      @surveys = @surveys.where("title LIKE ? OR description LIKE ?", kw, kw)
    end

    @surveys = @surveys.page(params[:page]).per(20)
  end

  def show
    @survey = Survey.includes(:items, :tags).find(params[:id])
    @items  = @survey.items.order(:display_order)
    @tags   = @survey.tags
  end
end
