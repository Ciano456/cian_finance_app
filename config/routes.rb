Rails.application.routes.draw do
  # Root goes to login
  root to: "sessions#new"

  # Authentication
  get    "/login",  to: "sessions#new"
  post   "/login",  to: "sessions#create"
  delete "/logout", to: "sessions#destroy", as: :logout

  # Customers full CRUD
  resources :customers

  # Invoices full CRUD + dashboard
  resources :invoices do
    collection do
      get :dashboard
    end
  end

  # invoice endpoints for picker / validation / exports
  scope :invoices do
    get  "/picker",           to: "invoices#picker",           as: :picker
    post "/validate",         to: "invoices#validate",         as: :validate
    post "/generate_kpi",     to: "invoices#generate_kpi",     as: :generate_kpi
    post "/generate_finance", to: "invoices#generate_finance", as: :generate_finance
  end

  # Reports page
  get "/reports", to: "invoices#reports", as: :reports
end
