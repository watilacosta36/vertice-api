# frozen_string_literal: true

class ProvisionNewTenantJob < ApplicationJob
  queue_as :default

  retry_on Net::ReadTimeout, wait: 5.seconds, attempts: 3

  def perform(customer_id, payment_data)
    customer = fetch_asaas_customer(customer_id)
    external_reference = payment_data["externalReference"]

    return unless customer

    user = User.find_or_initialize_by(email: customer["email"])
    
    user.asaas_customer_id = customer["id"]
    user.name = customer["name"] if user.new_record? || user.name.blank?
    user.password = "123456789" if user.password_digest.blank?
    user.subscription_status = :active
    user.subscription_expires_at = calculate_subscription_expires(external_reference)

    user.save!
  end

  private

  def fetch_asaas_customer(customer_id, api_client = ApiClient.new)
    response = api_client.get("customers/#{customer_id}")

    response.body
  end

  def calculate_subscription_expires(reference)
    case reference
    when "mensal"
      1.month.from_now
    when "semestral"
      6.months.from_now
    when "anual"
      1.year.from_now
    else
      nil # TODO: analisar se faz sentido.
    end
  end
end
