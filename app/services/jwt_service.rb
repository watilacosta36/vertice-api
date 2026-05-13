# frozen_string_literal: true

class JwtService
  SECRET = Rails.application.credentials.secret_key_base

  def self.encode(user, exp = 15.minutes.from_now)
    payload = {
      user_id: user.id,
      jti: SecureRandom.uuid,
      exp: exp.to_i,
      iat: Time.current.to_i
    }

    JWT.encode(payload, SECRET, "HS256")
  end

  def self.decode(token)
    body = JWT.decode(token, SECRET, true, { algorithm: "HS256" })[0]
    HashWithIndifferentAccess.new(body)
  rescue JWT::DecodeError
    nil
  rescue StandardError => e
    Airbrake.notify(e, component: "JwtService", method: "decode", token_class: token.class.name)
    nil
  end
end
