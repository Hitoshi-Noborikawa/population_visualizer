class SavedViewsController < ApplicationController
  before_action :set_saved_view, only: [:show, :destroy]

  def index
    @saved_views = SavedView.default_order
  end

  def new
    # unsafe_hせざる得ないのか
    @filters = params.to_unsafe_h.slice(
      'survey_id', 'item_id', 'year', 'prefecture_code', 'city_code', 'sex', 'age_group'
    ).to_json

    @saved_view = SavedView.new
  end

  def create
    @saved_view = SavedView.new(saved_view_params)
    if @saved_view.save
      flash[:notice] = "検索条件を「#{@saved_view.name}」として保存しました。"
      redirect_to saved_views_path
    else
      flash.now[:alert] = @saved_view.errors.full_messages.join(', ')
      # NOTE: 検索結果を維持するため
      @filters = saved_view_params[:filters]
      render :new
    end
  end

  def show
    hash = @saved_view.parsed_filters.symbolize_keys
    redirect_to townblock_statistics_path(hash)
  end

  def destroy
    @saved_view.destroy
    flash[:notice] = "検索条件を削除しました。"
    redirect_to saved_views_path
  end

  private

  def set_saved_view
    @saved_view = SavedView.find(params[:id])
  end

  def saved_view_params
    params.require(:saved_view).permit(:name, :filters)
  end
end
