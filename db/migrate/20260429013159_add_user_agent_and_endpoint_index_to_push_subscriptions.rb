class AddUserAgentAndEndpointIndexToPushSubscriptions < ActiveRecord::Migration[8.1]
  def change
    add_column :push_subscriptions, :user_agent, :string

    add_index :push_subscriptions, "(subscription->>'endpoint')",
              name: "index_push_subscriptions_on_endpoint",
              unique: true
  end
end
