# frozen_string_literal: true

module ErrorRecoverable
  extend ActiveSupport::Concern

  included do
    rescue_from StandardError, with: :handle_unexpected_error
    rescue_from ActiveRecord::RecordInvalid, with: :render_unprocessable_entity
  end

  private

  def handle_unexpected_error(exception)
    Airbrake.notify(exception,
                    controller: controller_name,
                    action: action_name,
                    params: request.filtered_parameters)

    render json: { error: "Ocorreu um erro interno no servidor. Nossa equipe já foi notificada." }, status: :internal_server_error
  end

  def render_unprocessable_entity(exception)
    render json: {
      error: "Erro de validação.",
      messages: exception.record.errors.full_messages
    }, status: :unprocessable_entity
  end
end