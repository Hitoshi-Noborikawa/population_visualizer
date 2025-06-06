Rails.application.routes.draw do
  get "surveys/index"
  get "surveys/show"
  get "up" => "rails/health#show", as: :rails_health_check

  root 'townblock_statistics#index'
  resources :surveys, only: [:index, :show]
  resources :townblock_statistics, only: [:index, :show]
  resources :comments, only: [:create]
end
