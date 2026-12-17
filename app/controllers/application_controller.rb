class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  def broadcast_loop_update(asset)
    Turbo::StreamsChannel.broadcast_action_to(
      "room_#{@room.id}_presentation", action: :update_media_loop,
      attributes: { media_id: asset.id, playback_token: @room.playback_token, repeating: asset.loop?.to_s }
    )
  end
end
