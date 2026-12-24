import { Controller } from "@hotwired/stimulus"

// Shows an "Enable notifications" button when this device can get push notifications but isn't subscribed.
// Permission is only requested on tap, which iOS requires.
export default class extends Controller {
  static targets = ["button"]
  static values = { locked: Boolean }

  async connect() {
    if (!this.supported) return

    const registration = await navigator.serviceWorker.ready
    const subscription = await registration.pushManager.getSubscription()

    if (subscription && !this.lockedValue) {
      await this.save(subscription) // re-sync in case the server lost it
    } else if (!subscription && Notification.permission !== "denied") {
      this.buttonTarget.hidden = false
    }
  }

  // The server renders the button hidden, so a page refresh mustn't hide it again.
  keepVisibility(event) {
    if (event.detail.attributeName === "hidden") event.preventDefault()
  }

  async subscribe() {
    if (this.lockedValue) return this.element.querySelector("dialog").showModal()

    if (await Notification.requestPermission() !== "granted") {
      this.buttonTarget.hidden = true
      return
    }

    const registration = await navigator.serviceWorker.ready
    const subscription = await registration.pushManager.subscribe({
      userVisibleOnly: true,
      applicationServerKey: this.urlBase64ToUint8Array(this.publicKey)
    })

    await this.save(subscription)
    this.buttonTarget.hidden = true
  }

  async save(subscription) {
    // Lets the server leave this device out when it is the one that logged a dose.
    document.cookie = `push_endpoint=${encodeURIComponent(subscription.endpoint)}; path=/; max-age=31536000; samesite=lax; secure`

    await fetch("/push_subscription", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-Token": document.querySelector('meta[name="csrf-token"]')?.content
      },
      body: JSON.stringify(subscription)
    })
  }

  get supported() {
    return "serviceWorker" in navigator && "PushManager" in window && "Notification" in window && Boolean(this.publicKey)
  }

  get publicKey() {
    return document.querySelector('meta[name="vapid-public-key"]')?.content
  }

  urlBase64ToUint8Array(base64String) {
    const padding = "=".repeat((4 - (base64String.length % 4)) % 4)
    const base64 = (base64String + padding).replace(/-/g, "+").replace(/_/g, "/")
    return Uint8Array.from(atob(base64), (char) => char.charCodeAt(0))
  }
}
