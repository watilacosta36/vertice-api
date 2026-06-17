# frozen_string_literal: true

module Checkouts
  class ProcessService
    def initialize(user, plan_id)
      @user = user
      @plan_id = plan_id
      @gateway = PaymentGateway::Client.new
    end

    def call
      gateway_customer = @gateway.create_customer(user: @user)

      @gateway.create_subscription(
        customer_id: gateway_customer[:gateway_id],
        plan_id: @plan_id,
      )
    end
  end
end