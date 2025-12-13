Rails.application.routes.draw do
  root to: "sessions#new"

  # Authentication
  get    "/login",  to: "sessions#new"
  post   "/login",  to: "sessions#create"
  delete "/logout", to: "sessions#destroy", as: :logout

  resources :customers

  # ✅ Custom invoice routes FIRST (prevents /invoices/:id catching them)
  get  "/invoices/picker",           to: "invoices#picker",           as: :picker
  post "/invoices/validate",         to: "invoices#validate",         as: :validate
  post "/invoices/generate_kpi",     to: "invoices#generate_kpi",     as: :generate_kpi
  post "/invoices/generate_finance", to: "invoices#generate_finance", as: :generate_finance
  get  "/invoices/reports",          to: "invoices#reports",          as: :reports
  get  "/invoices/dashboard",        to: "invoices#dashboard",        as: :dashboard

  # CRUD
  resources :invoices
end
