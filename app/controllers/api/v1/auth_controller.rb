# frozen_string_literal: true

module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_request!, only: [ :signup, :signin, :refresh ]

      def signup
        user = User.new(user_params)

        if user.save
          issue_tokens(user)

          render json: {
            session: { access_token: @access_token, user: UserBlueprint.render_as_json(user) }
          }, status: :created
        else
          render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def signin
        user = User.authenticate_by(email: user_params[:email], password: user_params[:password])

        if user
          issue_tokens(user)

          render json: {
            session: { access_token: @access_token, user: UserBlueprint.render_as_json(user) }
          }, status: :created
        else
          render json: { error: "Credenciais inválidas" }, status: :unauthorized
        end
      end

      def refresh
        payload = JwtService.decode(cookies[:refresh_token])

        if payload && !JwtDenylist.exists?(jti: payload[:jti])
          user = User.find_by(id: payload[:user_id])

          if user
            issue_tokens(user)
            render json: { access_token: @access_token }
          else
            render json: { error: "Usuário não encontrado" }, status: :unauthorized
          end
        else
          render json: { error: "Sessão expirada" }, status: :unauthorized
        end
      end

      def me
        render json: UserBlueprint.render(Current.user, root: :user)
      end

      def signout
        revoke_token(token_from_header)
        revoke_token(cookies[:refresh_token]) if cookies[:refresh_token].present?
        cookies.delete(:refresh_token)
        head :no_content
      end

      private

      def issue_tokens(user)
        @access_token = JwtService.encode(user)
        refresh_token = JwtService.encode(user, 7.days.from_now)

        cookies[:refresh_token] = {
          value: refresh_token,
          httponly: true,
          secure: Rails.env.production?,
          same_site: :lax,
          expires: 7.days.from_now,
          path: "/"
        }
      end

      def revoke_token(token)
        payload = JwtService.decode(token)

        return unless payload

        JwtDenylist.find_or_create_by!(jti: payload[:jti]) do |denylist|
          denylist.exp = Time.at(payload[:exp])
        end
      end

      def user_params = params.require(:auth).permit(:email, :password, :name)
    end
  end
end
