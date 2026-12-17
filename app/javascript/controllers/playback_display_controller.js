import { Controller } from "@hotwired/stimulus"
import { createConsumer } from "@rails/actioncable"

export default class extends Controller {
  static values = { room: String }

  connect() {
    this.consumer = createConsumer()
    this.subscription = this.consumer.subscriptions.create({ channel: "PlaybackChannel", room: this.roomValue }, {
      connected: () => this.report(),
      received: data => this.receive(data)
    })
    this.timer = setInterval(() => this.report(), 1000)
  }

  disconnect() {
    clearInterval(this.timer)
    this.consumer.disconnect()
  }

  report() {
    const media = document.querySelector("[data-playback-media]")
    if (!media || !this.subscription) return
    this.subscription.perform("relay", { kind: "status", id: media.dataset.playbackId, token: media.dataset.playbackToken,
      title: media.dataset.playbackTitle, time: media.currentTime, duration: Number.isFinite(media.duration) ? media.duration : 0, paused: media.paused })
  }

  receive(data) {
    if (data.kind === "request") return this.report()
    if (data.kind !== "command") return
    const media = document.querySelector("[data-playback-media]")
    if (!media || media.dataset.playbackId !== String(data.id) || media.dataset.playbackToken !== data.token) return
    if (data.command === "play") media.play().catch(() => this.report())
    if (data.command === "pause") media.pause()
    if (data.command === "seek" && Number.isFinite(data.time) && Number.isFinite(media.duration)) media.currentTime = Math.max(0, Math.min(data.time, media.duration))
    this.report()
  }
}
