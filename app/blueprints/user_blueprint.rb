# frozen_string_literal: true

class UserBlueprint < Blueprinter::Base
  identifier :id

  fields :email, :name, :subscription_expires_at, :subscription_status
end
