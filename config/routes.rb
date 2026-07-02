require "sidekiq/web"
require "sidekiq/cron/web" # adds the "Cron" tab to the Sidekiq dashboard

Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  mount Sidekiq::Web => "/sidekiq"
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  # get "up" => "rails/health#show", as: :rails_health_check
  root to: "users#ping"

  resources :newsletters, only: [:index, :new, :create, :show] do
    member do
      post :publish
      delete :delete
    end
  end

  resources :products do
    resources :grocery, shallow: true
  end
  # Defines the root path route ("/")
  # root "posts#index"
end
