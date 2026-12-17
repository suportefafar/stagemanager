class CreateQueueItems < ActiveRecord::Migration[8.1]
  def change
    create_table :queue_items do |t|
      t.references :room, null: false, foreign_key: true
      t.references :media_asset, null: false, foreign_key: { on_delete: :cascade }
      t.integer :position, null: false
      t.timestamps
    end
    add_index :queue_items, [ :room_id, :position ]
  end
end
