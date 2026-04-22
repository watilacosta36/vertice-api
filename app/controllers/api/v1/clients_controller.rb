# frozen_string_literal: true

module Api::V1
  class ClientsController < ApplicationController
    before_action :set_user, only: [ :index, :create, :destroy, :update ]

    def index
      clients = @user.clients

      render json: ClientBlueprint.render(clients, view: :extended)
    end

    def create
      client = @user.clients.build(client_params)

      if client.save
        render json: ClientBlueprint.render(client, view: :extended), status: :created
      else
        render json: { errors: client.errors }, status: :unprocessable_entity
      end
    end

    def destroy
      client = @user.clients.find(params[:id])
      client.destroy!

      render json: { success: true }, status: :no_content
    rescue ActiveRecord::RecordNotFound => e
      render json: { errors: "Registro não encontrado" }, status: :not_found
    end

    def update
      client = @user.clients.find(params[:id])

      if client.update(client_params)
        render json: ClientBlueprint.render(client), status: :ok
      else
        render json: { errors: client.errors }, status: :unprocessable_entity
      end
    end

    private

    def set_user
      @user = Current.user
    end

    def client_params = params.require(:client).permit(:name, :phone, :cpf, :email, :status)
  end
end
