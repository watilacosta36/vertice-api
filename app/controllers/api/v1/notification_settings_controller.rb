module Api::V1
  class NotificationSettingsController < ApplicationController
    def index
      notification_settings = authorize policy_scope(NotificationSetting)

      render json: NotificationSettingBlueprint.render(notification_settings, view: :normal)
    end

    def update
      scoped_settings = authorize policy_scope(NotificationSetting)

      settings = permitted_params.map do |setting_params|
        setting = scoped_settings.find_or_initialize_by(
          status: setting_params[:status]
        )

        setting.delay_minutes = setting_params[:delay_minutes]
        setting
      end

      if settings.all?(&:valid?)
        begin
          ActiveRecord::Base.transaction do
            settings.each(&:save!)
          end
          render json: { success: true }, status: :ok
        rescue StandardError => e
          Airbrake.notify(e, action: "update_notification_settings", user_id: Current.user.id)
          render json: { errors: [ "Não foi possível salvar as configurações no momento. Tente novamente." ] }, status: :unprocessable_entity
        end
      else
        errors = settings.flat_map { |setting| setting.errors.full_messages }.uniq
        render json: { errors: errors }, status: :unprocessable_entity
      end
    end

    private

    def permitted_params
      settings = params.permit(notification_setting: [ :status, :delay_minutes ]).require(:notification_setting)
      settings.is_a?(Array) ? settings : [ settings ]
    end
  end
end
