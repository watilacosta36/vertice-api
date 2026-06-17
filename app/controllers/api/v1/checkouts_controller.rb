module Api::V1
  class CheckoutsController < ApplicationController
    skip_before_action :authenticate_request!
    skip_after_action :verify_pundit_authorization

    def create_session
      plan_id = params[:plan]

      unless PlansConfig.valid?(plan_id)
        return render json: { error: "Plano inválido" }, status: :unprocessable_entity
      end

      plan = PlansConfig.find!(plan_id)

      payment_client = PaymentGateway::Client.new
      response = payment_client.checkout(payload: { plan: })

      render json: response.except(:status), status: response[:status]
    end
  end
end
