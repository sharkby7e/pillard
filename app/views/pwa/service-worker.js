self.addEventListener("push", (event) => {
  const { title, options } = event.data.json()
  event.waitUntil(Promise.all([
    self.registration.showNotification(title, options),
    clients.matchAll({ type: "window", includeUncontrolled: true })
      .then((windows) => windows.forEach((client) => client.postMessage("refresh")))
  ]))
})

// Tapping a notification brings Pillard to the front (or opens it) on its path, the home page for now.
self.addEventListener("notificationclick", (event) => {
  event.notification.close()
  const path = event.notification.data?.path || "/"

  event.waitUntil((async () => {
    const windows = await clients.matchAll({ type: "window", includeUncontrolled: true })
    const client = windows[0]

    if (client) {
      await client.focus()
      if (new URL(client.url).pathname !== path && "navigate" in client) await client.navigate(path)
      return
    }

    await clients.openWindow(path)
  })())
})
