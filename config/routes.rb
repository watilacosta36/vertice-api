Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  mount SolidQueue::Engine, at: "/solid-queue"

  namespace :api do
    namespace :v1 do
      scope "auth", controller: :auth do
        post :signup
        post :signin
        post :refresh
        get :me
        delete :signout
      end

      resources :clients, only: [ :index, :create, :destroy, :update ] do
        patch :status, on: :member
      end
    end
  end
end
