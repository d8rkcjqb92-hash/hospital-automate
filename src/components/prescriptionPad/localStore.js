// Temporary local copy of ink that the server has not confirmed yet, so a
// refresh, crash or lost connection never loses handwriting. IndexedDB holds
// it (ink can be megabytes); without IndexedDB it lives in memory only.

const DB_NAME = "hms-rxpad"
const STORE = "pending-pages"
const fallback = new Map()

function openDb() {
  return new Promise((resolve, reject) => {
    if (typeof indexedDB === "undefined") {
      reject(new Error("no indexedDB"))
      return
    }
    const request = indexedDB.open(DB_NAME, 1)
    request.onupgradeneeded = () => request.result.createObjectStore(STORE)
    request.onsuccess = () => resolve(request.result)
    request.onerror = () => reject(request.error)
  })
}

async function run(mode, action) {
  let db
  try {
    db = await openDb()
  } catch {
    return undefined
  }
  try {
    return await new Promise((resolve, reject) => {
      const transaction = db.transaction(STORE, mode)
      const request = action(transaction.objectStore(STORE))
      transaction.oncomplete = () => resolve(request?.result)
      transaction.onerror = () => reject(transaction.error)
      transaction.onabort = () => reject(transaction.error)
    })
  } finally {
    db.close()
  }
}

export const pendingKey = (prescriptionId, pageId) => `${prescriptionId}:${pageId}`

// value: {document, baseRevision, savedAt}
export async function putPending(key, value) {
  fallback.set(key, value)
  try {
    await run("readwrite", (store) => store.put(value, key))
  } catch {
    // Memory copy remains; a full or blocked store must never stop writing.
  }
}

export async function getPending(key) {
  try {
    const stored = await run("readonly", (store) => store.get(key))
    if (stored) return stored
  } catch {
    // fall through to memory
  }
  return fallback.get(key) || null
}

export async function deletePending(key) {
  fallback.delete(key)
  try {
    await run("readwrite", (store) => store.delete(key))
  } catch {
    // Nothing to clean up.
  }
}
