# frozen_string_literal: true

module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_request!, only: [
        :signup, :signin, :refresh, :password_reset_request, :verify_reset_token, :password_reset
      ]

      before_action :skip_authorizations!, only: [
        :signup, :signin, :refresh, :password_reset_request, :password_reset, :verify_reset_token
      ]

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

          token_issued_at = Time.zone.at(payload[:iat] || 0)

          if user && (user.tokens_invalidated_at.nil? || token_issued_at >= user.tokens_invalidated_at)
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
        authorize Current.user
        render json: UserBlueprint.render(Current.user, root: :user)
      end

      def signout
        authorize Current.user
        revoke_token(token_from_header)
        revoke_token(cookies[:refresh_token]) if cookies[:refresh_token].present?
        cookies.delete(:refresh_token)
        head :no_content
      end

      def password_reset_request
        user = User.find_by(email: params[:email])

        if user
          code = SecureRandom.alphanumeric(10)
          user.update_columns(password_reset_code: code, password_reset_expires_at: 1.hour.from_now)

          begin
            UserMailer.with(user: user, code: code).password_reset.deliver_later
          rescue StandardError => e
            Airbrake.notify(e, action: "password_reset_request", user_email: user.email)
          end
        end

        render json: { message: "Se o e-mail existir, você receberá um código." }, status: :ok
      end

      def verify_reset_token
        user = User.find_by(email: params[:email])

        if user && params[:token] == user.password_reset_code && user.password_reset_expires_at > Time.current
          render json: { message: "Código válido." }, status: :ok
        else
          render json: { error: "Código inválido ou expirado." }, status: :unprocessable_entity
        end
      end

      def password_reset
        user = User.find_by(email: params[:email])

        if user && params[:token] == user.password_reset_code && user.password_reset_expires_at > Time.current
          if user.update(
            password: params[:password],
            password_reset_code: nil,
            password_reset_expires_at: nil,
            tokens_invalidated_at: Time.current
          )

          issue_tokens(user)

          render json: {
            message: "Senha atualizada com sucesso.",
            access_token: @access_token,
            user: UserBlueprint.render_as_json(user)
          }, status: :ok
          else
            render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
          end
        else
          render json: { error: "Código inválido ou expirado." }, status: :unprocessable_entity
        end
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

        begin
          JwtDenylist.find_or_create_by!(jti: payload[:jti]) do |denylist|
            denylist.exp = Time.at(payload[:exp])
          end
        rescue StandardError => e
          Airbrake.notify(e, action: "revoke_token", jti: payload[:jti])
        end
      end

      def user_params = params.require(:auth).permit(:email, :password, :name)

      def skip_authorizations! = skip_authorization
    end
  end
end
