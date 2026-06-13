# frozen_string_literal: true

class DocumentService
  attr_reader :document, :file

  def initialize(document, file = nil)
    @document = document
    @file     = file
  end

  def create
    validate_file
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

  def destroy
    document_id = document.id

    if document.file.attached?
      begin
        document.file.purge
      rescue StandardError => err
        notify_error("Storage Delete Failed", err)

        return build_error_response(
          status: :internal_server_error,
          message: "Arquivo não removido do storage (banco pode ter sido revertido).",
          code: "STORAGE_DELETE_FAILED",
          doc_id: document_id,
          storage_deleted: false,
          db_deleted: false
        )
      end
    end

    destroy_document(document_id)
  end

  private

  def destroy_document(document_id)
    begin
      document.destroy!

      {
        success: true,
        status: :ok,
        message: "Documento excluído permanentemente.",
        meta: {
          document_id: document_id,
          deleted_at: Time.current.iso8601,
          storage_object_deleted: true,
          database_record_deleted: true,
        }
      }
    rescue StandardError => err
      notify_error("Database Delete Failed", err)

      build_error_response(
        status: :internal_server_error,
        message: "Falha parcial na exclusão. A equipe de suporte foi notificada.",
        code: "PARTIAL_DELETE_FAILED",
        doc_id: document_id,
        storage_deleted: true,
        db_deleted: false
      )
    end
  end

  def validate_file
    unless file.respond_to?(:original_filename) && file.respond_to?(:size) && file.respond_to?(:content_type)
      document.errors.add(:file, "é obrigatório e não pode estar vazio")
      raise ActiveRecord::RecordInvalid, document
    end
  end

  def notify_error(context, err)
    Airbrake.notify("DocumentService#destroy [#{context}], error: #{err.message}") if defined?(Airbrake)
  end

  def build_error_response(status:, message:, code:, doc_id:, storage_deleted:, db_deleted:)
    {
      success: false,
      status: status,
      error: message,
      error_code: code,
      meta: {
        document_id: doc_id,
        storage_object_deleted: storage_deleted,
        database_record_deleted: db_deleted,
      }
    }
  end
end
