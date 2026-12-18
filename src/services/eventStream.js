// Reads Server-Sent Events from a fetch() body. EventSource cannot be used:
// it only sends GET requests without our CSRF and hospital headers.

/** {kind, data} of one frame, or null for a comment (the server's heartbeat). */
function parseFrame(frame) {
  let kind = "message"
  const data = []
  for (const line of frame.split(/\r?\n/)) {
    if (line.startsWith("event:")) kind = line.slice("event:".length).trim()
    else if (line.startsWith("data:")) data.push(line.slice("data:".length).replace(/^ /, ""))
  }
  return data.length ? { kind, data: JSON.parse(data.join("\n")) } : null
}

/**
 * Calls onEvent(kind, data) for each event as it arrives, and onActivity for
 * every piece received, heartbeats included. Network pieces can end anywhere,
 * even inside a Hindi letter, so bytes are decoded as one stream.
 */
export async function readEventStream(body, onEvent, onActivity = () => {}) {
  const reader = body.getReader()
  const decoder = new TextDecoder()
  let buffer = ""
  try {
    for (;;) {
      const { done, value } = await reader.read()
      if (done) return
      onActivity()
      buffer += decoder.decode(value, { stream: true })
      const frames = buffer.split(/\r?\n\r?\n/)
      buffer = frames.pop()
      for (const frame of frames) {
        const event = parseFrame(frame)
        if (event) onEvent(event.kind, event.data)
      }
    }
  } finally {
    reader.releaseLock()
  }
}
