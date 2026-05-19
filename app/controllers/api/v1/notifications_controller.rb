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
    rescue StandardError => e
      Airbrake.notify(e, action: "subscribe_push_notification", user_id: Current.user.id)

      render json: {
        errors: ["Não foi possível registrar o dispositivo para notificações no momento. Tente novamente mais tarde."]
      }, status: :unprocessable_entity
    end

    def destroy_all
      authorize :notification, :destroy_all?

      Current.user.push_subscriptions.find_each(&:destroy!)

      render json: { message: 'Notificações desativadas.' }, status: :ok
    rescue ActiveRecord::RecordNotDestroyed => e
      Airbrake.notify(e, action: "destroy_all_push_notifications", user_id: Current.user.id)

      render json: {
        errors: ["Não foi possível desativar as notificações no momento. Tente novamente mais tarde."]
      }, status: :unprocessable_entity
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
