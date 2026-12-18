# Browsers commonly request an open-ended range when loading audio or video.
# Bound it so Active Storage can serve large files without exceeding its range limit.
class BoundedStorageRanges
  CHUNK_SIZE = 4 * 1024 * 1024

  def initialize(app)
    @app = app
  end

  def call(env)
    if env["REQUEST_METHOD"] == "GET" && env["PATH_INFO"].start_with?("/rails/active_storage/blobs/proxy/")
      if (range = /\Abytes=(\d+)-\z/.match(env["HTTP_RANGE"].to_s))
        start = range[1].to_i
        env["HTTP_RANGE"] = "bytes=#{start}-#{start + CHUNK_SIZE - 1}"
      end
    end

    @app.call(env)
  end
end
