require "sidekiq/web"

Rails.application.routes.draw do
  devise_for :users

  # Root route - storefront
  root "storefront#index"

  # Storefront routes
  get "storefront" => "storefront#index", as: :storefront
  get "products" => "products#index", as: :products
  get "products/:id" => "products#show", as: :product

  # Cart & checkout
  resource :cart, only: [:show] do
    post :add
    patch :update_item
    delete :remove_item
  end

  get "checkout" => "checkouts#new", as: :checkout
  post "checkout" => "checkouts#create"

  # Admin routes
  namespace :admin do
    resources :products
    resources :orders
    resources :locations, except: [:show]
    resources :inventory_sync_runners, only: [ :index ] do
      member { get :download }
    end
  end

  # Admin dashboard
  get "admin" => "admin#index", as: :admin

  # Sidekiq dashboard, admins only
  authenticate :user, ->(user) { user.admin? } do
    mount Sidekiq::Web => "/sidekiq"
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
