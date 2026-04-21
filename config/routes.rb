Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      post "auth/signup", to: "auth#signup"
      post "auth/signin", to: "auth#signin"
      post "auth/refresh", to: "auth#refresh"
      get "auth/me", to: "auth#me"
    end
  end
end
