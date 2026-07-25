# frozen_string_literal: true

module PaymentGateway
  module Adapters
    class Asaas < Base
      def initialize(api_client = ApiClient.new)
        @api_key = Rails.application.credentials.dig(:asaas, :api_key)
        @url = "https://api-sandbox.asaas.com/v3"
        @api_client = api_client
      end

      def checkout(payload:)
        response = post_request("checkouts", payload)
        body = response.body

        {
          id: body.is_a?(Hash) ? body["id"] : nil,
          checkout_url: body.is_a?(Hash) ? body["link"] : nil,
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
          externalReference: plan[:label].downcase,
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

        @api_client.post(endpoint, data)
      end
    end
  end
end
