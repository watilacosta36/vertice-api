module Api::V1
  class CheckoutsController < PublicController
    def create_session
      plan_id = params[:plan]

      unless PlansConfig.valid?(plan_id)
        return render json: { error: "Plano inválido" }, status: :unprocessable_entity
      end

      plan = PlansConfig.find!(plan_id)

      payment_client = PaymentGateway::Client.new
      response = payment_client.checkout(payload: { plan: })

      if response[:id]
        CheckoutSession.create!(
          gateway_checkout_session_id: response[:id],
          gateway_provider: ENV.fetch("PAYMENT_GATEWAY_PROVIDER", "asaas"),
          plan_id: plan_id,
          status: "pending"
        )
      end

      render json: response.except(:status, :id), status: response[:status]
    end
  end
end
