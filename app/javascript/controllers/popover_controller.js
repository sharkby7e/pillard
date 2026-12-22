import { Controller } from "@hotwired/stimulus"

// A bubble that opens from a button, and closes on a second tap, a tap elsewhere or Escape.
export default class extends Controller {
  static targets = ["button", "bubble"]

  toggle() {
    this.setOpen(this.bubbleTarget.hidden)
  }

  close() {
    this.setOpen(false)
  }

  closeOutside(event) {
    if (!this.element.contains(event.target)) this.close()
  }

  setOpen(open) {
    this.bubbleTarget.hidden = !open
    this.buttonTarget.setAttribute("aria-expanded", open.toString())
  }
}
