# frozen_string_literal: true

class CheckoutSession < ApplicationRecord
  validates :gateway_checkout_session_id, presence: true, uniqueness: true
  validates :gateway_provider, presence: true
  validates :plan_id, presence: true

  belongs_to :user, optional: true
end
