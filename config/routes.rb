require 'solid_queue_monitor'

Rails.application.routes.draw do
  mount SolidQueueMonitor::Engine => '/solid_queue'
  get "up" => "rails/health#show", as: :rails_health_check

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

      resources :notification_settings, only: [ :index ] do
        patch :update, on: :collection
      end

      resources :notifications, only: [] do
        post :subscribe, on: :collection
      end
    end
  end
end
