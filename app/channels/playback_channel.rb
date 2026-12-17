class PlaybackChannel < ApplicationCable::Channel
  def subscribed
    @room = Room.find_by(passcode: params[:room])
    return reject unless @room

    stream_from "playback_#{@room.id}"
  end

  def relay(data)
    @room.reload
    kind = data["kind"]
    return unless %w[request status command].include?(kind)
    if kind != "request"
      return unless data["token"].present? && data["token"] == @room.playback_token
      active = @room.current_audio || (!@room.video_stopped? && @room.current_media_asset&.video? && @room.current_media_asset)
      return unless active && active.id.to_s == data["id"].to_s
    end
    ActionCable.server.broadcast("playback_#{@room.id}", data.slice("kind", "token", "id", "command", "time", "duration", "paused", "title"))
  end
end
