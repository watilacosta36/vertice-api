class CreateClients < ActiveRecord::Migration[8.1]
  def change
    create_table :clients, id: :uuid do |t|
      t.string :name
      t.string :phone
      t.string :cpf
      t.string :email
      t.integer :status, default: 0
      t.datetime :last_status_changed_at
      t.references :tenant, type: :uuid, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end

    add_index :clients, :email
  end
end
