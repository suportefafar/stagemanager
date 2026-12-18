require "test_helper"

class BoundedStorageRangesTest < ActionDispatch::IntegrationTest
  test "serves an open-ended range of a large blob in bounded chunks" do
    file = Tempfile.new("large-audio")
    file.truncate(101.megabytes)
    file.rewind
    blob = ActiveStorage::Blob.create_and_upload!(io: file, filename: "large.mp3", content_type: "audio/mpeg")

    get rails_storage_proxy_path(blob), headers: { "Range" => "bytes=0-" }
    assert_response :partial_content
    assert_equal "bytes 0-4194303/#{blob.byte_size}", response.headers["Content-Range"]
    assert_equal 4.megabytes, response.body.bytesize

    get rails_storage_proxy_path(blob), headers: { "Range" => "bytes=104857600-" }
    assert_response :partial_content
    assert_equal "bytes 104857600-#{blob.byte_size - 1}/#{blob.byte_size}", response.headers["Content-Range"]
  ensure
    blob&.purge
    file&.close!
  end
end
