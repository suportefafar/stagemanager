# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_12_17_000002) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "media_assets", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "loop", default: false, null: false
    t.string "media_type"
    t.bigint "next_media_asset_id"
    t.integer "position", default: 0
    t.bigint "room_id", null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["next_media_asset_id"], name: "index_media_assets_on_next_media_asset_id"
    t.index ["room_id"], name: "index_media_assets_on_room_id"
  end

  create_table "presentations", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "room_id", null: false
    t.string "status"
    t.datetime "updated_at", null: false
    t.index ["room_id"], name: "index_presentations_on_room_id"
  end

  create_table "queue_items", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "media_asset_id", null: false
    t.integer "position", null: false
    t.bigint "room_id", null: false
    t.datetime "updated_at", null: false
    t.index ["media_asset_id"], name: "index_queue_items_on_media_asset_id"
    t.index ["room_id", "position"], name: "index_queue_items_on_room_id_and_position"
    t.index ["room_id"], name: "index_queue_items_on_room_id"
  end

  create_table "rooms", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "video_stopped", default: false, null: false
    t.bigint "current_audio_id"
    t.integer "current_slide"
    t.string "message"
    t.string "passcode"
    t.string "playback_token"
    t.integer "timer_duration"
    t.integer "timer_remaining"
    t.string "timer_status"
    t.datetime "updated_at", null: false
    t.index ["passcode"], name: "index_rooms_on_passcode", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "media_assets", "media_assets", column: "next_media_asset_id", on_delete: :nullify
  add_foreign_key "media_assets", "rooms"
  add_foreign_key "presentations", "rooms"
  add_foreign_key "queue_items", "media_assets", on_delete: :cascade
  add_foreign_key "queue_items", "rooms"
end
