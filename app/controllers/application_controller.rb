class ApplicationController < ActionController::API
  include ActionController::Cookies
  include Pundit::Authorization
  include Authenticated
  include Pagy::Method
  include ActiveStorage::SetCurrent

  after_action :verify_pundit_authorization

  rescue_from StandardError, with: :handle_unexpected_error

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity

  private

  def token_from_header = request.headers["Authorization"]&.split(" ")&.last

  def handle_unexpected_error(exception)
    Airbrake.notify(exception,
                    controller: controller_name,
                    action: action_name,
                    params: request.filtered_parameters)

    render json: { error: "Ocorreu um erro interno no servidor. Nossa equipe já foi notificada." }, status: :internal_server_error
  end

  def user_not_authorized
    render json: { error: "Você não possui permissão para realizar esta ação." }, status: :forbidden
  end

  def render_unprocessable_entity(exception)
    render json: {
      error: "Erro de validação.",
      messages: exception.record.errors.full_messages
    }, status: :unprocessable_entity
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
