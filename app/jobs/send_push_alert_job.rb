
class SendPushAlertJob < ApplicationJob
  queue_as :push_notifications

  include ActionView::Helpers::DateHelper

  def perform(client_id, delay)
    client = Client.find(client_id)
    client_status = I18n.t("enums.client.status.#{client.status}", locale: :"pt-BR")

    humanized_delay = distance_of_time_in_words(delay.minutes)
    payload_msg = "O cliente #{client.name} está no status '#{client_status}' por mais de #{humanized_delay}."
    payload = { title: "Alerta de Status do Cliente", body: payload_msg }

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
      rescue WebPush::ExpiredSubscription, WebPush::Unauthorized => e
         sub.destroy
         Rails.logger.info("WebPush subscription expired and removed: #{e.message}")
      rescue StandardError => e
         Airbrake.notify(e, job: "SendPushAlertJob", client_id: client.id, subscription_id: sub.id)
         Rails.logger.error("WebPush error for subscription #{sub.id}: #{e.message}")
      end
    end
  end
end
