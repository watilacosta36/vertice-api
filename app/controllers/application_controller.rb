class ApplicationController < ActionController::API
  include ActionController::Cookies

  before_action :authenticate_request!

  private

  def authenticate_request!
    payload = JwtService.decode(token_from_header)

    if payload && !JwtDenylist.exists?(jti: payload[:jti])
      Current.user = User.find_by(id: payload[:user_id])
    end

    render json: { error: "Não Autorizado" }, status: :unauthorized unless Current.user
  end

  def token_from_header = request.headers["Authorization"]&.split(" ")&.last
end
