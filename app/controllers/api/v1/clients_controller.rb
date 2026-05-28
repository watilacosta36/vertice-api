# frozen_string_literal: true

module Api::V1
  class ClientsController < ApplicationController
    before_action :set_user, only: [ :create, :destroy, :update ]
    before_action :find_client, only: [ :destroy, :update, :status, :documents ]

    def index
      clients = authorize policy_scope(Client)

      render json: ClientBlueprint.render(clients, view: :extended)
    end

    def create
      client = authorize @user.clients.build(client_params)

      if client.save
        render json: ClientBlueprint.render(client, view: :extended), status: :created
      else
        render json: { errors: client.errors }, status: :unprocessable_entity
      end
    end

    def destroy
      @client.destroy!

      head :no_content
    rescue ActiveRecord::RecordNotDestroyed => e
      Airbrake.notify(e, action: "destroy", client_id: @client.id, user_id: Current.user.id)
      render json: { errors: "Não foi possível excluir o cliente no momento." }, status: :unprocessable_entity
    end

    def update
      if @client.update(client_params)
        render json: ClientBlueprint.render(@client), status: :ok
      else
        render json: { errors: @client.errors }, status: :unprocessable_entity
      end
    end

    def status
      if @client.update(status_params)
        render json: ClientBlueprint.render(@client, view: :extended), status: :ok
      else
        render json: { errors: @client.errors }, status: :unprocessable_entity
      end
    end

    def documents
      document = DocumentService.new(permitter_document_params, @client.id).call

      render json: {
        data: DocumentBlueprint.render_as_json(document, view: :extended),
        message: "Documento enviado com sucesso."
      }, status: :created
    rescue ActiveRecord::RecordNotSaved => e
      Airbrake.notify(e, action: "create", client_id: @client.id, user_id: Current.user.id)

      render json: { errors: "Não foi possível salvar o documento no momento." }, status: :unprocessable_entity
    end

    private

    def set_user
      @user = Current.user
    end

    def find_client
      @user = set_user
      @client = authorize @user.clients.find(params[:id])
    rescue ActiveRecord::RecordNotFound => e
      render json: { errors: "Registro não encontrado" }, status: :not_found
    end

    def client_params = params.require(:client).permit(:name, :phone, :cpf, :email)

    def status_params = params.require(:client).permit(:status)

    def permitter_document_params = params.permit(:id, :document_type, :description, :file)
  end
end
