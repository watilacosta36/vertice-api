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

      namespace :webhooks do
        scope "asaas" do
          post :checkout_status, controller: :asaas
        end
      end

      resources :clients, only: [ :index, :create, :destroy, :update ] do
        member do
          patch :status
        end

        resources :documents, only: [ :index, :create, :destroy ] do
          collection do
            post :zip_download
          end

          member do
            post :signed_url
          end
        end
      end

      resources :notification_settings, only: [ :index ] do
        patch :update, on: :collection
      end

      resources :notifications, only: [] do
        collection do
          post :subscribe
          delete :destroy_all
        end
      end

      resource :checkout, only: [] do
        post :create_session
      end

      resources :leads, only: [ :create ]

      delete "account", to: "accounts#destroy"
      get "account/export", to: "accounts#export"
    end
  end
end
