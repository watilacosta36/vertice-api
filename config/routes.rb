require "solid_queue_monitor"

Rails.application.routes.draw do
  root to: ->(env) { [ 200, { "Content-Type" => "application/json" }, [ { status: "ok", message: "Vertice API is running" }.to_json ] ] }

  mount SolidQueueMonitor::Engine => "/solid_queue"
  get "up" => "rails/health#show", as: :rails_health_check

  mount LetterOpenerWeb::Engine, at: "/email" if Rails.env.development?

  namespace :api do
    namespace :v1 do
      scope "auth", controller: :auth do
        post :signup
        post :signin
        post :refresh
        get :me
        delete :signout
        post :password_reset_request
        post :verify_reset_token
        post :password_reset
      end

      resources :clients, only: [ :index, :create, :destroy, :update ] do
        patch :status, on: :member
      end

      resources :notification_settings, only: [ :index ] do
        patch :update, on: :collection
      end

      resources :notifications, only: [] do
        post :subscribe, on: :collection
        delete :destroy_all, on: :collection
      end

      namespace :webhooks do
        resources :asaas do
          post :subscription_created, on: :collection
        end
      end

      resources :leads, only: [ :create ]

      delete "account", to: "accounts#destroy"
      get "account/export", to: "accounts#export"
    end
  end
end
