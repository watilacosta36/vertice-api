module Api::V1
  class NotificationSettingsController < ApplicationController
    def index
      notification_settings = Current.user.notification_settings

      render json: NotificationSettingBlueprint.render(notification_settings, view: :normal)
    end

    def create
      settings = permitted_params.map do |setting_params|
        Current.user.notification_settings.build(setting_params)
      end

      if settings.all?(&:valid?)
        settings.each(&:save!)

        render json: { success: true }, status: :created
      else
        errors = settings.flat_map { |setting| setting.errors.full_messages }

        render json: { errors: errors }, status: :unprocessable_entity
      end
    end

    private

    def permitted_params
      params.permit(notification_setting: [ :status, :delay_minutes ]).require(:notification_setting)
    end
  end
end
