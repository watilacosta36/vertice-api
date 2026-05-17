# frozen_string_literal: true

class AddSubscriptionFieldsToUsers < ActiveRecord::Migration[7.1]
  def change
    add_column :users, :subscription_status, :string, default: 'inactive', null: false
    add_column :users, :subscription_expires_at, :datetime
    add_column :users, :asaas_customer_id, :string
    add_column :users, :asaas_subscription_id, :string
  end
end
