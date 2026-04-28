class NotificationSetting < ApplicationRecord
  belongs_to :user

  validates :delay_minutes, presence: true, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :status, presence: true, uniqueness: { scope: :user_id }

  enum :status, {
    in_analysis: 0,
    rejected: 1,
    waiting_launch: 2,
    credit_restriction: 3,
    pending_documentation: 4
  }
end
