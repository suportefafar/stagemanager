class AddNextMediaAssetToMediaAssets < ActiveRecord::Migration[8.1]
  def change
    add_column :rooms, :playback_token, :string
    add_reference :media_assets, :next_media_asset, foreign_key: { to_table: :media_assets, on_delete: :nullify }
  end
end
