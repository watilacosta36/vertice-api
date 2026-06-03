# frozen_string_literal: true

class DocumentPolicy < ApplicationPolicy
  class Scope < ApplicationPolicy::Scope
    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve = scope.joins(:client).where(clients: { tenant_id: user.id })
  end

  def index? = true

  def create?
    record.client.present? && record.client.tenant_id == user.id
  end
end


=begin
  "data": [
    {
      "id": "3f8a1c2d-9e4b-4f7a-b3d1-a2c5e8f1d4b7",
      "client_id": "a1b2c3d4-e5f6-7890-abcd-ef1234567890",
      "document_type": "rg",
      "document_type_label": "Cédula de Identidade",
      "original_filename": "rg_joao_silva.pdf",
      "content_type": "application/pdf",
      "size_bytes": 204800,
      "size_label": "200 KB",
      "uploaded_at": "2026-05-26T21:00:00Z",
      "uploaded_by_id": "b2c3d4e5-..."
    }
  ],
  "meta": {
    "current_page": 1,
    "per_page": 20,
    "total_count": 3,
    "total_pages": 1
  }
}
=end
