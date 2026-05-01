
class SendPushAlertJob < ApplicationJob
  queue_as :push_notifications

  def perform(client_id, delay)
    client      = Client.find(client_id)
    client_status = I18n.t("enums.client.status.#{client.status}", locale: :"pt-BR")

    payload_msg = "O cliente #{client.name} está no status '#{client_status}' por mais de #{delay} minutos."
    payload     = { title: "Alerta de Status do Cliente", body: payload_msg }

    client.tenant.push_subscriptions.find_each do |sub|
      begin
        WebPush.payload_send(
          message: payload.to_json,
          endpoint: sub.subscription["endpoint"],
          p256dh: sub.subscription.dig("keys", "p256dh"),
          auth: sub.subscription.dig("keys", "auth"),
          vapid: {
            subject: "mailto:watilafreire26@gmail.com",
            public_key: Rails.application.credentials.dig(:vapid, :public_key),
            private_key: Rails.application.credentials.dig(:vapid, :private_key)
          }
        )
      rescue WebPush::ExpiredSubscription => e
         sub.destroy
         Rails.logger.error("WebPush failed: #{e.message}")
      rescue StandardError => e
         Rails.logger.error("WebPush failed: #{e.message}")
      end
    end
  end
end
