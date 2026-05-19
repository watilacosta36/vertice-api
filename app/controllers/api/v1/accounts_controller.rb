module Api::V1
  class AccountsController < ApplicationController
    before_action :set_user, only: [ :destroy, :export ]

    def destroy
      skip_authorization

      return render json: { error: "Usuário não autenticado." }, status: :unauthorized unless @user

      ActiveRecord::Base.transaction do
        Lead.where(email: @user.email).find_each(&:destroy!)
        @user.destroy!
      end

      render json: { message: "Conta e dados excluídos com sucesso." }, status: :ok
    rescue ActiveRecord::RecordNotDestroyed => e
      Airbrake.notify(e, action: "destroy", user_id: @user&.id)

      render json: { error: "Não foi possível excluir a conta.", details: e.message }, status: :unprocessable_entity
    end

    def export
      skip_authorization

      data = {
        account: {
          email: @user&.email,
          name: @user&.name,
          created_at: @user&.created_at
        },
        clients: @user.clients.map {|c| c.slice(:name, :phone, :email, :created_at) },
        notification_settings: @user.notification_settings.map {|s| s.slice(:status, :delay_minutes) }
      }

      send_data data.to_json,
                filename: "acervo_imob_meus_dados_#{Date.today}.json",
                type: "application/json",
                disposition: "attachment"
    end

    private

    def set_user
      @user = Current.user
    end
  end
end
