import { Controller } from "@hotwired/stimulus"
import { createConsumer } from "@rails/actioncable"

export default class extends Controller {
  static values = { room: String, stopUrl: String }
  static targets = ["status", "progress", "elapsed", "duration", "toggle", "stop", "playLabel", "pauseLabel"]

  connect() {
    this.consumer = createConsumer()
    this.subscription = this.consumer.subscriptions.create({ channel: "PlaybackChannel", room: this.roomValue }, {
      connected: () => this.subscription.perform("relay", { kind: "request" }),
      disconnected: () => this.clear(),
      received: data => this.receive(data)
    })
    this.timer = setInterval(() => { if (this.lastUpdate && Date.now() - this.lastUpdate > 4000) this.clear() }, 1000)
  }

  disconnect() { clearInterval(this.timer); this.consumer.disconnect() }

  receive(data) {
    if (data.kind !== "status") return
    this.lastUpdate = Date.now()
    this.current = data
    this.statusTarget.textContent = data.title || "Mídia em reprodução"
    this.toggleTarget.disabled = this.stopTarget.disabled = false
    this.playLabelTarget.classList.toggle("d-none", !data.paused)
    this.pauseLabelTarget.classList.toggle("d-none", data.paused)
    this.progressTarget.disabled = !(data.duration > 0)
    this.progressTarget.max = data.duration || 0
    if (document.activeElement !== this.progressTarget) this.progressTarget.value = data.time || 0
    this.elapsedTarget.textContent = this.format(data.time)
    this.durationTarget.textContent = this.format(data.duration)
  }

  clear() {
    this.current = null
    this.lastUpdate = 0
    this.statusTarget.textContent = "Aguardando a tela de apresentação."
    this.toggleTarget.disabled = this.stopTarget.disabled = this.progressTarget.disabled = true
    this.playLabelTarget.classList.remove("d-none")
    this.pauseLabelTarget.classList.add("d-none")
    this.progressTarget.value = 0
    this.elapsedTarget.textContent = this.durationTarget.textContent = "0:00"
  }

  format(value) {
    const seconds = Math.floor(Number(value) || 0)
    const hours = Math.floor(seconds / 3600)
    const minutes = Math.floor(seconds / 60) % 60
    return (hours ? `${hours}:${String(minutes).padStart(2, "0")}` : String(minutes)) + `:${String(seconds % 60).padStart(2, "0")}`
  }

  command(command, time) {
    if (this.current) this.subscription.perform("relay", { kind: "command", id: this.current.id, token: this.current.token, command, time })
  }
  toggle() { if (this.current) this.command(this.current.paused ? "play" : "pause") }
  seek() { this.command("seek", Number(this.progressTarget.value)) }
  async stop() {
    if (!this.current) return
    const token = document.querySelector('meta[name="csrf-token"]')?.content
    const response = await fetch(this.stopUrlValue, { method: "PATCH", headers: { "Content-Type": "application/json", "X-CSRF-Token": token }, body: JSON.stringify({ playback_token: this.current.token }) })
    if (response.ok) this.clear()
  }
}
