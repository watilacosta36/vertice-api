# frozen_string_literal: true

module PaymentGateway
  module Adapters
    class Base
      def checkout(payload:)
        raise NotImplementedError, "#{self.class} has not implemented method '#{__method__}'"
      end
    end
  end
end
