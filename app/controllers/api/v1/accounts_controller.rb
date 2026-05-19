module Api::V1
  class AccountsController < ApplicationController

    def destroy
      skip_authorization
      user = Current.user

      return render json: { error: "Usuário não autenticado." }, status: :unauthorized unless user

      ActiveRecord::Base.transaction do
        Lead.where(email: user.email).find_each(&:destroy!)
        user.destroy!
      end

      render json: { message: "Conta e dados excluídos com sucesso." }, status: :ok
    rescue ActiveRecord::RecordNotDestroyed => e
      Airbrake.notify(e, action: "destroy", user_id: user&.id)

      render json: { error: "Não foi possível excluir a conta.", details: e.message }, status: :unprocessable_entity
    end
  end
end
