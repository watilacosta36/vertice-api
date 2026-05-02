class ApplicationController < ActionController::API
  include ActionController::Cookies

  before_action :authenticate_request!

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
end
