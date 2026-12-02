import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

// Replaces the browser's window.confirm used by data-turbo-confirm with a
// styled <dialog>. Optional data-confirm-title / data-confirm-button on the
// form override the default "Delete task?" / "Delete task" labels.
export default class extends Controller {
  static targets = ["title", "message", "confirmButton"]

  connect() {
    this.defaults = {
      title: this.titleTarget.textContent,
      button: this.confirmButtonTarget.textContent
    }
    Turbo.config.forms.confirm = (message, element) => this.confirm(message, element)
  }

  confirm(message, element) {
    this.titleTarget.textContent = element?.dataset.confirmTitle || this.defaults.title
    this.confirmButtonTarget.textContent = element?.dataset.confirmButton || this.defaults.button
    this.messageTarget.textContent = message
    this.element.returnValue = ""
    this.element.showModal()

    return new Promise((resolve) => {
      this.element.addEventListener("close", () => resolve(this.element.returnValue === "confirm"), { once: true })
    })
  }
}
