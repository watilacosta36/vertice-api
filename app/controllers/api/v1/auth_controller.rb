# frozen_string_literal: true

module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_request!, only: [:signup, :signin, :refresh]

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
      end

      def refresh
      end

      private

      def issue_tokens(user)
        @access_token = JwtService.encode(user)
        refresh_token =  JwtService.encode(user, 7.days.from_now)

        cookies.signed[:refresh_token] = {
          value: refresh_token,
          httponly: true,
          secure: Rails.env.production?,
          same_site: :strict,
          expires: 7.days.from_now
        }
      end

      def revoke_token(token)
        payload = JwtService.decode(token)

        JwtDenylist.create!(
          jti: payload[:jti],
          exp: Time.at(payload[:exp])
        ) if payload
      end

      def user_params
        params.require(:auth).permit(:email, :password)
      end
    end
  end
end

# signup / signin
# {
#   "session": {
#     "access_token": "eyJhbGciOiJIUzI1NiIsInR...",
#     "user": {
#       "id": "uuid-do-usuario",
#       "email": "corretor@exemplo.com"
#     }
#   }
# }