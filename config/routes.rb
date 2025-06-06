Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root 'townblock_statistics#index'
  resources :townblock_statistics, only: [:index, :show]
end
