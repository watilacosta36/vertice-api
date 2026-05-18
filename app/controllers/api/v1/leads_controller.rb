# frozen_string_literal: true

module Api::V1
  class LeadsController < ApplicationController
    skip_before_action :authenticate_request!, only: [ :create ]
    skip_after_action :verify_pundit_authorization

    def create
      lead = Lead.new(lead_params.merge(submitted_at: Time.current)) # TODO: remover submitted_at do model e do banco.

      if lead.save
        render json: { message: "Lead salvo com sucesso." }, status: :created
      else
        render json: { errors: lead.errors.full_messages }, status: :unprocessable_entity
      end
    end

    private

    def lead_params
      params.require(:lead).permit(:name, :email, :plan, :consented_at, :consent_version)
    end
  end
end
