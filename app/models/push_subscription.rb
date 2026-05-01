class PushSubscription < ApplicationRecord
  belongs_to :user

  validates :subscription, presence: true
  validates :subscription, uniqueness_on_jsonb_key: { key: 'endpoint' }
end
