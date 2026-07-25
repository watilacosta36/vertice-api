class CreateCheckoutSessions < ActiveRecord::Migration[8.1]
  def change
    create_table :checkout_sessions, id: :uuid do |t|
      t.string :gateway_checkout_session_id, null: false
      t.string :gateway_provider, null: false
      t.string :plan_id, null: false
      t.string :status, default: "pending"

      t.timestamps
    end

    add_index :checkout_sessions, :gateway_checkout_session_id, unique: true
  end
end
