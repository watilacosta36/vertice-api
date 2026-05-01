class CheckClientsStatusJob < ApplicationJob
  queue_as :default

  def perform
    NotificationSetting.find_each do |setting|
      target_time = setting.delay_minutes.minutes.ago

      clients_to_alert = Client.where(tenant_id: setting.user_id, status: setting.status)
                               .where(last_status_changed_at: (target_time - 1.minute)..target_time)

      clients_to_alert.each do |client|
        SendPushAlertJob.perform_later(client.id, setting.delay_minutes)
      end
    end
  end
end
