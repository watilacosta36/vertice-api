class Client < ApplicationRecord
  belongs_to :tenant, class_name: "User"
  has_many :documents, dependent: :destroy

  encrypts :cpf, deterministic: true

  validates :cpf, uniqueness: true
  validates :phone, presence: true
  validates :name, presence: true

  enum :status, {
    in_analysis: 0,
    rejected: 1,
    waiting_launch: 2,
    credit_restriction: 3,
    pending_documentation: 4
  }, default: :in_analysis

  before_save :set_last_status_changed_at, if: :will_save_change_to_status?

  private

  def set_last_status_changed_at
    self.last_status_changed_at = Time.current
  end
end
