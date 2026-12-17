import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String, id: Number, token: String }

  finished() {
    const token = document.querySelector('meta[name="csrf-token"]')?.content
    fetch(this.urlValue, {
      method: "POST",
      headers: { "Content-Type": "application/json", "X-CSRF-Token": token },
      body: JSON.stringify({ media_asset_id: this.idValue, playback_token: this.tokenValue })
    })
  }
}
