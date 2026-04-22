# frozen_string_literal: true

class ClientBlueprint < Blueprinter::Base
  identifier :id

  fields :tenant_id, :name, :phone, :cpf, :email, :status, :last_status_changed_at, :created_at
end