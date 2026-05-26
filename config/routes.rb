Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"

  # Auth routes
  post "api/auth/register", to: "api/authentication#register"
  post "api/auth/login", to: "api/authentication#login"

  # Resources routes
  namespace :api do
    resources :assets
    resources :locations

    # Dashboard routes
    get "dashboard/asset_summary", to: "dashboard#asset_summary"
    get "dashboard/total_locations", to: "dashboard#total_locations"
    get "dashboard/location_summary", to: "dashboard#location_summary"
    get "dashboard/recent_activities", to: "dashboard#recent_activities"
  end
end
