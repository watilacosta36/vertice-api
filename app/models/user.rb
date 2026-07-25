class User < ApplicationRecord
  has_secure_password

  has_many :clients, foreign_key: "tenant_id", dependent: :destroy, inverse_of: :tenant
  has_many :notification_settings, dependent: :destroy
  has_many :push_subscriptions, dependent: :destroy

  validates :password, presence: true, on: :create
  validates :email, uniqueness: true, presence: true

  enum :profile, {
    member: 0,
    admin: 1
  }, default: :member

  enum :subscription_status, {
    active: "active",
    expired: "expired",
    cancelled: "cancelled"
  }
end
