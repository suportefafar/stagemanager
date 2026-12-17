class QueueItemsController < ApplicationController
  before_action :set_room

  def create
    asset = @room.media_assets.find(params[:media_asset_id])
    error = nil
    updated_playback = nil
    @room.with_lock do
      items = @room.queue_items.includes(:media_asset).to_a
      image_index = items.index { |item| item.media_asset.media_type == "image" }
      if @room.current_media_asset&.image?
        error = "Não é possível adicionar mídias à fila enquanto uma imagem está sendo exibida."
      elsif image_index && (params[:before_image] != "1" || asset.media_type == "image")
        error = "Há uma imagem na fila. Nenhuma mídia pode ser adicionada depois dela."
      else
        index = image_index || items.length
        items.insert(index, @room.queue_items.create!(media_asset: asset, position: index))
        items.each_with_index { |item, position| item.update!(position: position) }
        active = @room.current_audio || (@room.current_media_asset unless @room.video_stopped?)
        if active && %w[audio video].include?(active.media_type) && active.loop?
          active.update!(loop: false)
          updated_playback = active.media_type == "audio" ? "audio_player" : "presentation_display"
        end
      end
    end
    broadcast_updates(updated_playback) unless error
    redirect_to media_room_path(@room.passcode), error ? { alert: error } : { notice: "Mídia adicionada à fila." }
  end

  def destroy
    @room.with_lock { @room.queue_items.find(params[:id]).destroy! }
    broadcast_updates
    redirect_to media_room_path(@room.passcode), notice: "Mídia removida da fila."
  end

  def move
    error = nil
    @room.with_lock do
      items = @room.queue_items.includes(:media_asset).to_a
      index = items.index { |item| item.id == params[:id].to_i }
      raise ActiveRecord::RecordNotFound unless index
      destination = index + (params[:direction] == "up" ? -1 : 1)
      if destination.between?(0, items.length - 1)
        items[index], items[destination] = items[destination], items[index]
        if items[0...-1].any? { |item| item.media_asset.media_type == "image" }
          error = "A imagem deve permanecer no final da fila."
        else
          items.each_with_index { |item, position| item.update!(position: position) }
        end
      end
    end
    broadcast_updates unless error
    redirect_to media_room_path(@room.passcode), error ? { alert: error } : {}
  end

  private

  def set_room
    @room = Room.find_by!(passcode: params[:room_passcode])
  end

  def broadcast_updates(playback_target = nil)
    @room.reload
    Turbo::StreamsChannel.broadcast_replace_to("room_#{@room.id}_media", target: "media_panel", partial: "rooms/media_panel", locals: { room: @room })
    if playback_target
      Turbo::StreamsChannel.broadcast_replace_to("room_#{@room.id}_presentation", target: playback_target, partial: "rooms/#{playback_target}", locals: { room: @room })
    end
  end
end
