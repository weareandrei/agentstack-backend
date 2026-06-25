Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  post "account/create" => "account#create_account"
  post "account/login" => "account#login"
  post "account/refresh" => "account#refresh"

  get  "account/api_key" => "api_keys#show"
  post "account/api_key/rotate" => "api_keys#rotate"

  get  "projects" => "projects#index"
  post "projects" => "projects#create"
  patch "projects/:project_id" => "projects#update"
  delete "projects/:project_id" => "projects#destroy"
  post "projects/:project_id/rotate_token" => "projects#rotate_token"
  get  "projects/:project_id/logs" => "logs/jwt#index"

  post "ingest" => "logs/api#create"
  get  "logs" => "logs/api#index"

  get "redis/ping" => "redis_demo#ping"
end
