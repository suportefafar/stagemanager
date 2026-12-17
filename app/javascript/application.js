// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import { Turbo } from "@hotwired/turbo-rails"
import "controllers"

Turbo.StreamActions.update_media_loop = function() {
  const media = Array.from(document.querySelectorAll("[data-playback-media]"))
    .find(element => element.dataset.playbackId === this.getAttribute("media_id") &&
      element.dataset.playbackToken === this.getAttribute("playback_token"))
  if (media) media.loop = this.getAttribute("repeating") === "true"
}
