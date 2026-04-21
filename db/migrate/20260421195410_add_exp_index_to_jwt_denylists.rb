class AddExpIndexToJwtDenylists < ActiveRecord::Migration[8.1]
  def change
    add_index :jwt_denylists, :exp
  end
end
