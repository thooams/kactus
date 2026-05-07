Rails.application.routes.draw do
  resources :quotes do
    member do
      patch :lock
      get :edit_name
      get :name
    end
    resources :quote_items, only: %i[create edit update destroy]
  end
  resources :items, only: %i[index create]

  get "up" => "rails/health#show", as: :rails_health_check

  root "quotes#index"
end
