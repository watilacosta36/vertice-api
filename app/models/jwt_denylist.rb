# frozen_string_literal: true

class JwtDenylist < ApplicationRecord
  validates :exp, presence: true
  validates :jti, presence: true
end
