class ApplicationController < ActionController::API
  include ActionController::Cookies
  include Pundit::Authorization

  after_action :verify_pundit_authorization
  before_action :authenticate_request!

  rescue_from StandardError, with: :handle_unexpected_error

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def authenticate_request!
    payload = JwtService.decode(token_from_header)

    if payload && !JwtDenylist.exists?(jti: payload[:jti])
      user = User.find_by(id: payload[:user_id])

      if user
        token_issued_at = Time.zone.at(payload[:iat] || 0)

        if user.tokens_invalidated_at.nil? || token_issued_at >= user.tokens_invalidated_at
          Current.user = user
        end
      end
    end

    render json: { error: "Sessão expirada. Por favor, faça login novamente." }, status: :unauthorized unless Current.user
  end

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

  def pundit_user = Current.user

  def verify_pundit_authorization
    if action_name == "index"
      verify_policy_scoped
    else
      verify_authorized
    end
  end
end
