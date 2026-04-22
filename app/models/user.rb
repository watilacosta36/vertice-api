class User < ApplicationRecord
  has_secure_password

  has_many :clients, foreign_key: 'tenant_id', dependent: :destroy, inverse_of: :tenant

  validates :email, :password, presence: true
end
