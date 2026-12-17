class QueueItem < ApplicationRecord
  belongs_to :room
  belongs_to :media_asset
end
