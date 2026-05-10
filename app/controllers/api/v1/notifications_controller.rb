module Api::V1
  class NotificationsController < ApplicationController
    def subscribe
      authorize :notification, :subscribe?

      push_sub = Current.user.push_subscriptions.build(push_subscription_params)

      if push_sub.save
        render json: { success: true }, status: :created
      else
        render json: { errors: push_sub.errors.full_messages }, status: :unprocessable_entity
      end
    end

    private

    def push_subscription_params
      permitted_subscription = params.require(:notification).permit(:endpoint, :expirationTime, keys: [ :p256dh, :auth ])

      {
        user_agent: request.user_agent,
        subscription: permitted_subscription.to_h
      }
    end
  end
end
