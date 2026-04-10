Rails.application.routes.draw do
  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'
  resources :documents, only: [:index, :create, :destroy]
  
  post "query", to: "query#ask"
  
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
