# frozen_string_literal: true

class ClientBlueprint < Blueprinter::Base
  identifier :id

  fields :name, :phone, :cpf, :email

  view :extended do
    fields :status, :last_status_changed_at, :created_at, :tenant_id
  end
end
