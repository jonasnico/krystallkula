Rails.application.routes.draw do
  root "portal#show"
  get "spaatelefonen", to: "questions#index"

  resource :session
  resource :invitation, only: %i[show create], path: "bli-med"
  resources :invitation_links, only: %i[index create destroy], path: "invitasjoner"
  resources :questions, only: %i[show new create edit update destroy] do
    get :confirm_deletion, on: :member

    resource :cancellation, only: %i[new create], module: :questions
    resource :pick, only: :update
    resource :result, only: :create
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
