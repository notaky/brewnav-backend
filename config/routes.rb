Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      get "health_check", to: "health_check#index"
      resource :anonymous_user, only: [:create, :show]
      resources :recipes, only: [:index, :show, :create, :update, :destroy]
    end
  end
end
