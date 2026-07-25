# frozen_string_literal: true

class ProvisionNewTenantJob < ApplicationJob
  queue_as :default

  retry_on Net::ReadTimeout, wait: 5.seconds, attempts: 3

  def perform(payment_data)
    customer = fetch_asaas_customer(payment_data["customer"])
    checkout_session_id = payment_data["checkoutSession"]

    return unless customer

    checkout_session = CheckoutSession.find_by(
      gateway_provider: ENV.fetch("PAYMENT_GATEWAY_PROVIDER", "asaas"),
      gateway_checkout_session_id: checkout_session_id
    )
    plan_id = checkout_session&.plan_id || payment_data["externalReference"]

    user = User.find_or_initialize_by(email: customer["email"])

    is_new_account = user.new_record? || user.password_digest.blank?
    temp_password = SecureRandom.alphanumeric(12) if is_new_account

    user.asaas_customer_id = customer["id"]
    user.name = customer["name"] if user.new_record? || user.name.blank?
    user.password = temp_password if is_new_account
    user.subscription_status = :active
    user.subscription_expires_at = calculate_subscription_expires(plan_id)

    if user.save!
      checkout_session&.update!(status: "active", user: user)
      if is_new_account
        UserMailer.welcome_email(user, temp_password).deliver_later
      end
    end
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
      Airbrake.notify("Referência de plano para cálculo desconhecida. Reference: #{reference}")
      nil # TODO: analisar se faz sentido.
    end
  end
end
