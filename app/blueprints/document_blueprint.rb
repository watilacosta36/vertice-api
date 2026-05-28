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
end
