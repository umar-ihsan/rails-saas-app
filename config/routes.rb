Rails.application.routes.draw do
  # Devise authentication routes
  devise_for :users

  root "home#index"

  # Authenticated routes
  authenticate :user do
    get '/dashboard', to: 'dashboard#index', as: 'dashboard'
    resource :organization, path: 'settings', only: [:show, :edit, :update]

    scope '/team' do
      resources :members, controller: 'admin/members', as: 'team_members' do
        collection do
          get :invite
          post :send_invitation
        end
      end
    end

    resources :projects do
      member do
        delete 'remove_file/:attachment_id', action: :remove_file, as: :remove_file
      end
    end

    resource :subscription, path: 'billing', only: [:show, :edit] do
      member do
        post :create_checkout_session
        get :success
        post :manage_billing
      end
    end
  end

  # Webhook routes (outside authentication)
  post '/webhooks/stripe', to: 'webhooks#stripe'

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
