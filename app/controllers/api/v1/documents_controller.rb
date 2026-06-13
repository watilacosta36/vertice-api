module Api::V1
  class DocumentsController < ApplicationController
    def index
      pagy, documents = pagy(:offset, policy_scope(@client.documents))

      render json: DocumentBlueprint.render(
        documents,
        view: :extended,
        root: :data,
        meta: {
          current_page: pagy.page,
          per_page: pagy.limit,
          total_count: pagy.count,
          total_pages: pagy.last
        }
      ), status: :ok
    end

    def create
      document = authorize @client.documents.build(permitter_document_params.except(:file))

      DocumentService.new(document, permitter_document_params[:file]).create

      render json: {
        data: DocumentBlueprint.render_as_json(document, view: :extended),
        message: "Documento enviado com sucesso."
      }, status: :created
    rescue ActiveRecord::RecordNotSaved => e
      Airbrake.notify(e, action: "create", client_id: @client.id, user_id: Current.user.id)

      render json: { errors: "Não foi possível salvar o documento no momento." }, status: :unprocessable_entity
    end

    def destroy
      document = authorize @client.documents.find(params[:id])

      result = DocumentService.new(document).destroy

      render json: result.except(:success, :status), status: result[:status]
    end

    def signed_url
      document = authorize @client.documents.find(params[:id])

      if document.file.attached?
        render json: {
          data: DocumentBlueprint.render_as_json(document, view: :signed_url),
        }
      else
        render json: { error: "Documento não existe ou não pertence aos seus clientes." }, status: :not_found
      end
    end

    def zip_download
      ids = params[:document_ids]
      if ids.blank?
        return render json: { error: "Selecione ao menos 1 documento." }, status: :unprocessable_entity
      end

      documents = policy_scope(@client.documents).where(id: ids)

      zip_data, filename = ZipDocumentsService.new(documents, @client.name).call

      # Mantemos o cabeçalho de rede no controller (evita cache no proxy/nginx)
      response.headers["X-Accel-Buffering"] = "no"

      send_data zip_data, type: "application/zip", filename: filename
    rescue => err
      Airbrake.notify("ZIP download failed: #{err.message}\n#{err.backtrace&.first(5)&.join("\n")}")
      render json: { error: "Falha ao gerar o arquivo. Tente novamente." },
             status: :internal_server_error
    end

    private

    def permitter_document_params = params.permit(:client_id, :document_type, :description, :file)
  end
end
