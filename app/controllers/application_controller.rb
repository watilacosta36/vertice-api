class ApplicationController < ActionController::API
  include ActionController::Cookies
  include Pundit::Authorization
  include Authenticated
  include Pagy::Method
  include ActiveStorage::SetCurrent
  include ErrorRecoverable

  after_action :verify_pundit_authorization

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def token_from_header = request.headers["Authorization"]&.split(" ")&.last

  def user_not_authorized
    render json: { error: "Você não possui permissão para realizar esta ação." }, status: :forbidden
  end

  def pundit_user = Current.user

  def verify_pundit_authorization
    if action_name == "index"
      verify_policy_scoped
    else
      verify_authorized
    end
  end
end
