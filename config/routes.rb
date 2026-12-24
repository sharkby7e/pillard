Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  root "pets#index"

  resources :pets, only: [ :index ] do
    resources :dosings, only: [ :index, :create ]
  end

  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  resource :unlock, only: :create
  resource :push_subscription, only: [ :create, :destroy ]

  # Catch-all for pet pages: keep it last so it doesn't swallow the routes above.
  get "/:id", to: "pets#show", as: "pet"
end
