class CreateChunks < ActiveRecord::Migration[8.0]
  def change
    create_table :chunks do |t|
      t.references :document, null: false, foreign_key: true
      t.text :content
      t.text :cleaned_content
      t.integer :chunk_index
      t.integer :word_count

      t.timestamps
    end
  end
end
