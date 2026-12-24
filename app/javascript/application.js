// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"

// A suspended PWA comes back showing whatever it last rendered, so fetch the page again.
// Not while a modal is open: leaving to copy the password shouldn't close it.
const refresh = () => {
  if (!document.querySelector("dialog[open]")) Turbo.visit(location.href, { action: "replace" })
}

document.addEventListener("visibilitychange", () => {
  if (document.visibilityState === "visible") refresh()
})

if ("serviceWorker" in navigator) {
  // The worker sends this on each push, for a window that's already in front.
  navigator.serviceWorker.addEventListener("message", (event) => {
    if (event.data === "refresh" && document.visibilityState === "visible") refresh()
  })

  navigator.serviceWorker.register("/service-worker.js", { scope: "/" })
}
