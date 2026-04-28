class CreateNotificationSettings < ActiveRecord::Migration[8.1]
  def change
    create_table :notification_settings, id: :uuid do |t|
      t.references :user, type: :uuid, null: false, foreign_key: true
      t.integer :status, null: false, default: 0
      t.integer :delay_minutes, null: false, default: 0

      t.timestamps
    end

    add_index :notification_settings, [ :user_id, :status ], unique: true
  end
end
