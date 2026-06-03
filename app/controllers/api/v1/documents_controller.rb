module Api::V1
  class DocumentsController < ApplicationController
    def index
      documents = policy_scope(@client.documents)

      render json: documents, status: :ok
    end

    def create
      document = authorize DocumentService.new(permitter_document_params, @client.id).call

      render json: {
        data: DocumentBlueprint.render_as_json(document, view: :extended),
        message: "Documento enviado com sucesso."
      }, status: :created
    rescue ActiveRecord::RecordNotSaved => e
      Airbrake.notify(e, action: "create", client_id: @client.id, user_id: Current.user.id)

      render json: { errors: "Não foi possível salvar o documento no momento." }, status: :unprocessable_entity
    end

    private

    def permitter_document_params = params.permit(:client_id, :document_type, :description, :file)
  end
end
