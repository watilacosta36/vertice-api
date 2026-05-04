module Api::V1
  class NotificationSettingsController < ApplicationController
    def index
      notification_settings = authorize policy_scope(NotificationSetting)

      render json: NotificationSettingBlueprint.render(notification_settings, view: :normal)
    end

    def update
      settings = permitted_params.map do |setting_params|
        setting = Current.user.notification_settings.find_or_initialize_by(
          status: setting_params[:status]
        )

        setting.delay_minutes = setting_params[:delay_minutes]
        setting
      end

      if settings.all?(&:valid?)
        settings.each(&:save)

        render json: { success: true }, status: :created
      else
        errors = settings.flat_map { |setting| setting.errors.full_messages }.uniq
        render json: { errors: errors }, status: :unprocessable_entity
      end
    end

    private

    def permitted_params
      params.permit(notification_setting: [ :status, :delay_minutes ]).require(:notification_setting)
    end
  end
end
