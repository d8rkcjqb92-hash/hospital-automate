// Small helpers for the chat: which conversation this tab has open, request
// ids, and turning stored messages into what the window shows.

const STORAGE_KEY = "hms_chat"

/** The hospital chosen in the header or the patient sidebar, as a number. */
export function selectedHospitalId() {
  try {
    const saved = JSON.parse(localStorage.getItem("selectedHospital") || "null")
    const id = saved && typeof saved === "object" ? saved.id : saved
    return id && /^\d+$/.test(String(id)) ? Number(id) : null
  } catch {
    return null
  }
}

// Only the id is kept, per tab: the messages are health information and are
// always read back from the server, which checks whose they are.
export function rememberConversation(hospitalId, conversationId) {
  try {
    if (conversationId) sessionStorage.setItem(STORAGE_KEY, JSON.stringify({ hospitalId, conversationId }))
    else sessionStorage.removeItem(STORAGE_KEY)
  } catch {
    // Storage unavailable (private mode): the chat is not reopened after a reload.
  }
}

export function rememberedConversation(hospitalId) {
  try {
    const saved = JSON.parse(sessionStorage.getItem(STORAGE_KEY) || "null")
    return saved && saved.hospitalId === hospitalId ? saved.conversationId : null
  } catch {
    return null
  }
}

/** A UUID v4. crypto.randomUUID only exists on https and localhost. */
export function newRequestId() {
  if (crypto.randomUUID) return crypto.randomUUID()
  const bytes = crypto.getRandomValues(new Uint8Array(16))
  const versioned = bytes.map((byte, i) => (i === 6 ? (byte & 0x0f) | 0x40 : i === 8 ? (byte & 0x3f) | 0x80 : byte))
  const hex = [...versioned].map((byte) => byte.toString(16).padStart(2, "0")).join("")
  return [hex.slice(0, 8), hex.slice(8, 12), hex.slice(12, 16), hex.slice(16, 20), hex.slice(20)].join("-")
}

/** Stored messages as the window shows them; a reply carries its question's intent. */
export function fromHistory(messages) {
  return messages.map((message, index) => ({
    id: `saved-${message.id}`,
    serverId: message.id,
    role: message.role,
    text: message.content,
    time: new Date(message.created_at),
    status: message.status || "complete",
    intent: message.role === "assistant" ? messages[index - 1]?.intent || "" : message.intent,
  }))
}

/**
 * What to tell the user when a request fails. English; the caller translates
 * it. The server's own sentences (already in the chosen language) pass through.
 */
export function chatErrorMessage(error) {
  if (error?.status === 401) return "Please sign in to use the AI assistant."
  if (error?.status === 409) return "This question is still being answered. Please wait a moment."
  if (error?.isNetworkError || !error?.status) {
    return "I can't reach the hospital server right now. Please try again in a moment."
  }
  return error.message || "Sorry, something went wrong. Please try again."
}
