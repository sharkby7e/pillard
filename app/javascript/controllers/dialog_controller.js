import { Controller } from "@hotwired/stimulus"

// A modal that opens from a button, and closes on Cancel, Escape or a tap outside it.
export default class extends Controller {
  static targets = ["dialog", "error"]

  open() {
    this.dialogTarget.showModal()
  }

  close() {
    this.dialogTarget.close()
  }

  // However it was closed, open it fresh next time.
  reset() {
    this.errorTarget.textContent = ""
    this.dialogTarget.querySelector("form").reset()
  }

  closeFromBackdrop(event) {
    if (event.target === this.dialogTarget) this.close()
  }
}
