Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root 'townblock_statistics#index'
  resources :surveys, only: [:index, :show]
  resources :townblock_statistics, only: [:index, :show]
  resources :comments, only: [:create]
  resources :saved_views, only: [:index, :new, :create, :show, :destroy]
end
