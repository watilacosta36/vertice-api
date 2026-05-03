# frozen_string_literal: true

module Api::V1
  class ClientsController < ApplicationController
    before_action :set_user, only: [ :create, :destroy, :update ]
    before_action :find_client, only: [ :destroy, :update, :status ]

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

      render json: { success: true }, status: :no_content
    rescue ActiveRecord::RecordNotFound => e
      render json: { errors: "Registro não encontrado" }, status: :not_found
    end

    def update
      @client.update!(client_params)

      render json: ClientBlueprint.render(@client), status: :ok
    end

    def status
      if @client.update(status_params)
        render json: ClientBlueprint.render(@client, view: :extended), status: :ok
      else
        render json: { errors: @client.errors }, status: :unprocessable_entity
      end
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
  end
end
