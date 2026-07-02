module Api::V1::Webhooks
  class AsaasController < PublicController
    before_action :verify_asaas_token

    def checkout_status
      event = params[:event]

      if event == "PAYMENT_CONFIRMED"
        customer_id = params.dig(:payment, :customer)
        payment_data = params[:payment]&.to_unsafe_h

        ProvisionNewTenantJob.perform_later(customer_id, payment_data)
      end

      head :created
    end

    private

    def verify_asaas_token
      provided_token = request.headers["asaas-access-token"]
      expected_token = Rails.application.credentials.dig(:asaas, :webhook_auth_token)

      if provided_token.blank? || !ActiveSupport::SecurityUtils.secure_compare(provided_token, expected_token.to_s)
        head :unauthorized
      end
    end
  end
end
