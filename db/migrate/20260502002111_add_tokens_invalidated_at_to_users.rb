class AddTokensInvalidatedAtToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :tokens_invalidated_at, :datetime
  end
end
