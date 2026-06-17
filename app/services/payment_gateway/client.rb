# frozen_string_literal: true

module PaymentGateway
  class Client
    attr_reader :adapter

    def initialize(provider = default_provider)
      @adapter = instantiate_adapter(provider)
    end

    def method_missing(method_name, ...)
      if @adapter.respond_to?(method_name)
        @adapter.public_send(method_name, ...)
      else
        super
      end
    end

    def respond_to_missing?(method_name, include_private = false)
      @adapter.respond_to?(method_name) || super
    end

    private

    def default_provider
      ENV.fetch("PAYMENT_GATEWAY", "asaas").to_sym
    end

    def instantiate_adapter(provider)
      case provider
      when :asaas
        PaymentGateway::Adapters::Asaas.new
      else
        raise ArgumentError, "Gateway de pagamento desconhecido: #{provider}"
      end
    end
  end
end