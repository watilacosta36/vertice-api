# frozen_string_literal: true

class NotificationSettingBlueprint < Blueprinter::Base
  identifier :id

  fields :status, :delay_minutes

  view :normal do
    exclude :id
  end
end
