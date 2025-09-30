Rails.application.routes.draw do
  root 'forecasts#index'
  post '/forecast', to: 'forecasts#show'
end
