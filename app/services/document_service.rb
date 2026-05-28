# frozen_string_literal: true

class DocumentService
  attr_reader :file, :document_params, :client_id

  def initialize(params = {}, client_id = nil)
    @file            = params[:file]
    @document_params = params.except(:file, :id)
    @client_id       = client_id
  end

  def call
    document_type_label = Document.chose_document_type_label(document_params[:document_type])
    document_params.merge!(
      client_id:,
      document_type_label:,
      original_filename: file.original_filename,
      content_type: file.content_type,
      size_bytes: file.size,
      size_label: ActiveSupport::NumberHelper.number_to_human_size(file.size),
      uploaded_by_id: Current.user.id,
    )

    Document.create!(document_params)
  end
end
