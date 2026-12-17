require "test_helper"

class QueueItemsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @room = rooms(:one)
    @room.media_assets.destroy_all
    post room_media_assets_url(@room.passcode), params: { media_asset: { files: [
      fixture_file_upload("test_audio.wav", "audio/wav"),
      fixture_file_upload("test_audio.wav", "audio/wav"),
      fixture_file_upload("test_image.png", "image/png")
    ] } }
    @audio, @other_audio = @room.media_assets.audios.order(:id).last(2)
    @image = @room.media_assets.slides.order(:id).last
    @room.update!(current_slide: 3)
  end

  test "displayed image blocks adding to the queue with a warning" do
    @room.update!(current_slide: @room.media_assets.slides.pluck(:id).index(@image.id) + 1)
    assert_no_difference "QueueItem.count" do
      post room_queue_items_url(@room.passcode), params: { media_asset_id: @audio.id }
    end
    assert_redirected_to media_room_path(@room.passcode)
    assert_match(/imagem está sendo exibida/, flash[:alert])
  end

  test "image blocks appending but permits insertion before it" do
    post room_queue_items_url(@room.passcode), params: { media_asset_id: @image.id }
    assert_no_difference "QueueItem.count" do
      post room_queue_items_url(@room.passcode), params: { media_asset_id: @audio.id }
    end
    assert_match(/imagem na fila/, flash[:alert])
    post room_queue_items_url(@room.passcode), params: { media_asset_id: @audio.id, before_image: "1" }
    assert_equal [ @audio.id, @image.id ], @room.queue_items.pluck(:media_asset_id)
  end

  test "reorders and removes items without moving image from the end" do
    [ @audio, @other_audio, @image ].each { |asset| post room_queue_items_url(@room.passcode), params: { media_asset_id: asset.id } }
    item = @room.queue_items.second
    patch move_room_queue_item_url(@room.passcode, item), params: { direction: "up" }
    assert_equal [ @other_audio.id, @audio.id, @image.id ], @room.queue_items.pluck(:media_asset_id)
    patch move_room_queue_item_url(@room.passcode, @room.queue_items.last), params: { direction: "up" }
    assert_match(/final da fila/, flash[:alert])
    delete room_queue_item_url(@room.passcode, item)
    assert_equal [ @audio.id, @image.id ], @room.queue_items.pluck(:media_asset_id)
  end

  test "completion consumes queue once and advances playback" do
    @audio.update!(loop: false)
    @room.update!(current_audio_id: @audio.id, playback_token: "first")
    @room.queue_items.create!(media_asset: @other_audio, position: 0)
    @room.queue_items.create!(media_asset: @image, position: 1)
    post media_finished_room_url(@room.passcode), params: { media_asset_id: @audio.id, playback_token: "first" }
    assert_equal @other_audio.id, @room.reload.current_audio_id
    assert_not @other_audio.reload.loop?
    assert_equal [ @image.id ], @room.queue_items.pluck(:media_asset_id)
    post media_finished_room_url(@room.passcode), params: { media_asset_id: @audio.id, playback_token: "first" }
    assert_equal [ @image.id ], @room.queue_items.pluck(:media_asset_id)
  end
end
