import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

// Replaces the browser's confirm() for data-turbo-confirm with a styled <dialog>.
// The form can set data-confirm-button to label the confirm button.
// Esc, Cancel or a click on the backdrop answer "no".
export default class extends Controller {
  static targets = ["message", "confirm"]

  connect() {
    this.defaultLabel = this.confirmTarget.textContent
    Turbo.config.forms.confirm = (message, form) => this.ask(message, form)
  }

  ask(message, form) {
    this.messageTarget.textContent = message
    this.confirmTarget.textContent = form?.dataset.confirmButton || this.defaultLabel
    this.element.returnValue = ""
    this.element.showModal()

    return new Promise((resolve) => {
      this.element.addEventListener("close", () => resolve(this.element.returnValue === "confirm"), { once: true })
    })
  }

  backdropClick(event) {
    if (event.target === this.element) this.element.close()
  }
}
