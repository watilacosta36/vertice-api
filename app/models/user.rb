class User < ApplicationRecord
  has_secure_password

  has_many :clients, foreign_key: "tenant_id", dependent: :destroy, inverse_of: :tenant
  has_many :notification_settings, foreign_key: "user_id", dependent: :destroy, inverse_of: :user

  validates :email, :password, presence: true
end
