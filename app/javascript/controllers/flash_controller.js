import { Controller } from "@hotwired/stimulus"

// A flash message toast: closes on its button, and hides itself after a few
// seconds when autohide is on (notices; alerts stay until closed).
export default class extends Controller {
  static values = { autohide: Boolean, delay: { type: Number, default: 5000 } }

  connect() {
    if (this.autohideValue) this.timeout = setTimeout(() => this.close(), this.delayValue)
  }

  close() {
    clearTimeout(this.timeout)
    this.element.remove()
  }

  disconnect() {
    clearTimeout(this.timeout)
  }
}
