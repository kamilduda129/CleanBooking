Rails.application.routes.draw do
  namespace :agency do
    get "schedule/index"

    get "bookings/index"
  end
  get "support/index"
  # Devise authentication
  devise_for :customers
  devise_for :cleaners
  devise_for :agency_admins

  # Subdomain Routes (Agency Tenant)
  constraints(subdomain: /.+/) do
    namespace :agency do
      get "/", to: "dashboard#index"

      resources :customers do
        collection do
          get :tab_data
          get :lookup
        end
      end

      resources :users, only: [ :index, :show, :new, :create, :edit, :update, :destroy ]

      resources :bookings

      get "schedule", to: "schedule#index", as: :schedule
      get "schedule/events", to: "schedule#events", as: :schedule_events
      get "schedule/:view", to: "schedule#index", as: :schedule_view
      get "schedule/:view/:filter", to: "schedule#index", as: :schedule_view_filter
      get "schedule/:view/:filter/:date", to: "schedule#index", as: :schedule_view_filter_date

      resources :gift_cards do
        collection do
          get :export
        end
      end

      resources :services
      resources :payments
      resources :settings
      resources :cleaners
      resources :teams do
        collection do
          get :search_cleaners
        end
      end

      # Domain Settings
      get "domain", to: "domain#index", as: :domain
      get "domain/api-keys", to: "domain#api_keys", as: :domain_api_keys
      get "domain/pricing-parameters", to: "domain#pricing_parameters", as: :domain_pricing_parameters
      post "domain/generate-api-key", to: "domain#generate_api_key", as: :domain_generate_api_key
      delete "domain/delete-api-key/:key_id", to: "domain#delete_api_key", as: :domain_delete_api_key
      get "domain/api-keys/:id/value", to: "domain#get_api_key_value", as: :domain_api_key_value
      post "domain/create-pricing-parameter", to: "domain#create_pricing_parameter", as: :domain_create_pricing_parameter
      patch "domain/update-pricing-parameter/:parameter_id", to: "domain#update_pricing_parameter", as: :domain_update_pricing_parameter
      delete "domain/delete-pricing-parameter/:parameter_id", to: "domain#delete_pricing_parameter", as: :domain_delete_pricing_parameter
      resources :discounts
    end

    namespace :cleaner do
      get "/", to: "dashboard#index"

      resources :bookings
      resources :payouts
      resources :teams
      resources :availability
    end

    namespace :customer do
      get "/", to: "dashboard#index"

      resources :bookings
      resources :payments
      resources :messages
      resources :profiles
    end
  end

  # Main Domain Routes
  constraints subdomain: "" do
    namespace :admin do
      get "/", to: "dashboard#index"

      get "dashboard/kpis", to: "dashboard#kpis"
      get "dashboard/sales_trend", to: "dashboard#sales_trend"

      get "purchases", to: "dashboard#all_purchases"

      get "support-chat", to: "support#index"
      get "support/messages", to: "support#messages"

      resources :packages do
        member { get :agencies_using_package }
      end
      resources :agencies do
        member do
          post :impersonate
          post :send_password_reset
          post :change_plan
        end
        collection { post :stop_impersonating }
      end
      resources :messages
      resources :users do
        member do
          post :disable
          post :enable
          post :invite
          post :reset_password
        end
      end
      resources :roles do
        member { get :admin_users_using_role }
      end

      get "help", to: "help#index"

      # General Settings
      namespace :general do
        get "/", to: "site_settings#index", as: :website_settings

        get "site-settings", to: "site_settings#index"
        get "logo-favicon", to: "logo_favicon#index"
        get "email-config", to: "email_config#index"
        get "cookie-consent", to: "cookie_consent#index"
      end

      # Frontend Settings
      namespace :frontend do
        get "/", to: "hero_section#index", as: :settings
        get "hero-section", to: "hero_section#index"
        get "pages-settings", to: "pages_settings#index"
        get "services", to: "services#index"
        get "testimonials", to: "testimonials#index"
        get "blog-category", to: "blog_category#index"
        get "manage-blog", to: "manage_blog#index"
        get "seo-settings", to: "seo_settings#index"
      end
    end
  end

  root "home#index"
end
