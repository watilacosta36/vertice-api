class AddUserIdToCheckoutSessions < ActiveRecord::Migration[8.1]
  def change
    add_reference :checkout_sessions, :user, type: :uuid, foreign_key: true, null: true
  end
end
