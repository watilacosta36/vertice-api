# frozen_string_literal: true

class DocumentBlueprint < Blueprinter::Base
  identifier :id

  fields :client_id,
         :document_type,
         :document_type_label,
         :original_filename,
         :content_type,
         :size_bytes,
         :size_label,
         :uploaded_by_id

  view :extended do
    field :uploaded_at do |document, _|
      document.created_at
    end
  end

  view :signed_url do
    excludes :client_id, :document_type, :document_type_label, :size_bytes, :size_label, :uploaded_by_id

    field :signed_url do |document, _|
      document.file.url(expires_in: 5.minutes)
    end

    field :expires_at do
      5.minutes.from_now
    end

    field :expires_in_seconds do
      300
    end
  end
end
