class MediaAsset < ApplicationRecord
  belongs_to :room
  belongs_to :next_media_asset, class_name: "MediaAsset", optional: true
  has_many :queue_items, dependent: :destroy
  has_one_attached :file

  validates :file, presence: true
  validate :next_media_asset_in_same_room

  def next_media_asset_in_same_room
    return if next_media_asset_id.blank?
    unless room.media_assets.where(id: next_media_asset_id).where.not(id: id).exists? && %w[video audio].include?(media_type)
      errors.add(:next_media_asset_id, "deve ser outra mídia da mesma sala")
    end
  end

  scope :ordered, -> { order(:position) }
  scope :slides, -> { where(media_type: %w[image video]).ordered }
  scope :audios, -> { where(media_type: "audio").ordered }

  before_create :set_position
  before_create :set_audio_loop_default

  def image?
    file.content_type&.start_with?("image/")
  end

  def video?
    file.content_type&.start_with?("video/")
  end

  def audio?
    file.content_type&.start_with?("audio/")
  end

  def slide?
    image? || video?
  end

  private

  def set_position
    return if media_type == "audio"
    self.position = (room.media_assets.slides.maximum(:position) || 0) + 1
  end

  def set_audio_loop_default
    self.loop = true if media_type == "audio"
  end
end
