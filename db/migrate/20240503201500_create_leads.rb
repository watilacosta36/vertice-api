# frozen_string_literal: true

class CreateLeads < ActiveRecord::Migration[7.1]
  def change
    create_table :leads do |t|
      t.string :name,         null: false
      t.string :email,        null: false
      t.string :plan,         null: false
      t.datetime :submitted_at

      t.timestamps
    end

    add_index :leads, :email
  end
end
