# frozen_string_literal: true

class Lead < ApplicationRecord
  validates :name,  presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :plan,  inclusion: { in: %w[mensal semestral anual] }
end
