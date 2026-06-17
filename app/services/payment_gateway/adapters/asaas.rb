# frozen_string_literal: true

module PaymentGateway
  module Adapters
    class Asaas < Base
      def initialize
        @api_key = Rails.application.credentials.dig(:asaas, :api_key)
        @url = "https://api-sandbox.asaas.com/v3"
      end

      def checkout(payload:)
        response = post_request("checkouts", payload)
        response_parsed = JSON.parse(response.body)

        {
          checkout_url: response_parsed["link"],
          status: response.status
        }
      end

      private

      def post_request(endpoint, payload)
        plan = payload.fetch(:plan)

        data = {
          billingTypes: ["CREDIT_CARD"],
          chargeTypes: plan[:charge_types],
          minutesToExpire: 15,
          callback: {
            cancelUrl: "http://0.0.0.0:8080/checkout/cancelado",
            expiredUrl: "http://0.0.0.0:8080/checkout/expirado",
            successUrl: "http://0.0.0.0:8080/checkout/sucesso"
          },
          items: [
            {
              name: plan[:label],
              quantity: 1,
              value: plan[:price_brl]
            }
          ]
        }

        unless plan[:label].to_s.downcase == "mensal"
          data[:installment] = { maxInstallmentCount: plan[:installments] }
        end

        conn = Faraday.new(
          url: @url,
          headers: {
            "accept": "application/json",
            "User-Agent": "Acervoimob",
            "content-type": "application/json",
            "access_token": @api_key
          }
        )

        conn.post(endpoint) do |req|
          req.body = data.to_json
        end
      end
    end
  end
end
