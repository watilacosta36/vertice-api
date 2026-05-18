module Api::V1::Webhooks
  class AsaasController < ApplicationController
    skip_before_action :authenticate_request!, only: [ :subscription_created ]
    skip_after_action :verify_pundit_authorization

    def subscription_created
      asaas_token = ENV.fetch("ASAAS_WEBHOOK_TOKEN", "whsec_ZOxd5-SE6b5Xd9QaPmaah462ereMBcM4wFDlfD9AHps") # TODO: Adicionar no credentials

      unless asaas_token && ActiveSupport::SecurityUtils.secure_compare(request.headers["asaas-access-token"], asaas_token)
        Rails.logger.warn "Tentativa de acesso não autorizado ao webhook do Asaas."
        return render json: { error: "Unauthorized" }, status: :unauthorized
      end

      request_body = request.body.read
      payload = JSON.parse(request_body)

      Rails.logger.info "====== Asaas Webhook Payload Received ======"
      Rails.logger.info payload.to_json
      Rails.logger.info "============================================"

      render json: { received: true }, status: :ok
    end
  end
end

# TODO: Adicionar no credentials
# Chave teste de API ASAAS
# $aact_hmlg_000MzkwODA2MWY2OGM3MWRlMDU2NWM3MzJlNzZmNGZhZGY6OjI2YzQ4MmFjLWRmNjMtNGZlYy04YThlLTkzNzRkYTdmNjVhMTo6JGFhY2hfYzVkMGFjYmEtZTc0Yi00MTZlLThmZmQtZTk2N2JhMWNlOTQ0