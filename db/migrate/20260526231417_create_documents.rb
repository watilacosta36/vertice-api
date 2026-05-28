class CreateDocuments < ActiveRecord::Migration[8.1]
  def change
    create_table :documents, id: :uuid do |t|
      t.references :client, type: :uuid, null: false, foreign_key: true
      t.string :document_type, null: false
      t.string :document_type_label, null: false
      t.string :description
      t.string :original_filename
      t.string :content_type
      t.integer :size_bytes
      t.string :size_label
      t.string :uploaded_by_id

      t.timestamps
    end
  end
end
