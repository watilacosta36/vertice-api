# frozen_string_literal: true

module Authenticated
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_request!
    before_action :set_user
    before_action :find_client
  end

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

  def find_client
    client_id_param = params[:client_id] || (controller_name == "clients" ? params[:id] : nil)
    return unless client_id_param.present?

    client = @user.clients.find(client_id_param)

    if controller_name == "clients"
      @client = authorize(client)
    else
      @client = authorize(client, :show?)
    end
  rescue ActiveRecord::RecordNotFound => e
    render json: { errors: "Registro não encontrado" }, status: :not_found
  end

  def set_user
    @user = Current.user
  end
end
