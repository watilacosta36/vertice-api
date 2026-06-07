# frozen_string_literal: true

class DocumentService
  attr_reader :document, :file

  def initialize(document, file)
    @document = document
    @file     = file
  end

  def create
    document.document_type_label = Document.chose_document_type_label(document.document_type)
    
    document.assign_attributes(
      original_filename: file.original_filename,
      content_type: file.content_type,
      size_bytes: file.size,
      size_label: ActiveSupport::NumberHelper.number_to_human_size(file.size),
      uploaded_by_id: Current.user.id,
    )

    document.file.attach(file)
    document.save!
    document
  end
end
