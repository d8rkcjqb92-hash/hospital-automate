import { useCallback, useEffect, useRef, useState } from "react"
import api from "../../services/api.js"
import { deletePending, getPending, pendingKey, putPending } from "./localStore.js"

// Save states shown to the doctor. "saved" appears only after the server has
// confirmed the write to its storage layer; until then the ink is also kept in
// a local recovery copy.
export const SAVE_STATE = {
  SAVED: "saved",
  UNSAVED: "unsaved",
  SAVING: "saving",
  OFFLINE: "offline",
  FAILED: "failed",
  CONFLICT: "conflict",
}

export const DEBOUNCE_MS = 1500
export const PERIODIC_MS = 15000
const LOCAL_WRITE_MS = 250
const MAX_RETRY_MS = 30000

const isUnreachable = (error) => Boolean(error?.isNetworkError) || (typeof navigator !== "undefined" && navigator.onLine === false)

/**
 * Autosave of one page's ink: debounced after each change, retried
 * periodically and when the connection returns, stored locally first, and
 * compare-and-set against the page revision so two devices cannot silently
 * overwrite each other.
 */
export function usePageAutosave({ prescriptionId, pageId, revision, enabled }) {
  const [state, setState] = useState(SAVE_STATE.SAVED)
  const [lastSavedAt, setLastSavedAt] = useState(null)
  const [conflict, setConflict] = useState(null)
  const key = pendingKey(prescriptionId, pageId)
  const base = useRef(revision)
  const latest = useRef(null) // {document, version}
  const savedVersion = useRef(0)
  const version = useRef(0)
  const inFlight = useRef(null)
  const timers = useRef({ debounce: null, local: null, retry: null })
  const retryDelay = useRef(PERIODIC_MS)
  const alive = useRef(true)

  const set = useCallback((next) => {
    if (alive.current) setState(next)
  }, [])

  const saveNow = useCallback(async () => {
    if (inFlight.current) return inFlight.current
    const run = async () => {
      while (latest.current && latest.current.version > savedVersion.current) {
        const attempt = latest.current
        set(SAVE_STATE.SAVING)
        try {
          const saved = await api.rxpad.savePage(prescriptionId, pageId, base.current, attempt.document)
          base.current = saved.revision
          savedVersion.current = attempt.version
          retryDelay.current = PERIODIC_MS
          if (alive.current) setLastSavedAt(new Date(saved.saved_at || Date.now()))
        } catch (error) {
          if (error?.status === 409 && error.body?.details?.code === "conflict") {
            const reason = error.body.details.reason
            const serverRevision = Number(error.body.details.server_revision)
            set(SAVE_STATE.CONFLICT)
            if (alive.current) setConflict({ reason, serverRevision, message: error.body.details.message })
            return false
          }
          set(isUnreachable(error) ? SAVE_STATE.OFFLINE : SAVE_STATE.FAILED)
          retryDelay.current = Math.min(MAX_RETRY_MS, retryDelay.current * 2)
          return false
        }
      }
      // Only now has the server confirmed everything up to the latest change.
      await deletePending(key)
      set(SAVE_STATE.SAVED)
      return true
    }
    inFlight.current = run().finally(() => {
      inFlight.current = null
    })
    return inFlight.current
  }, [key, pageId, prescriptionId, set])

  // Called with the page's document after every change.
  const markDirty = useCallback((document) => {
    if (!enabled) return
    version.current += 1
    latest.current = { document, version: version.current }
    set(SAVE_STATE.UNSAVED)
    clearTimeout(timers.current.local)
    timers.current.local = setTimeout(() => {
      putPending(key, { document, baseRevision: base.current, savedAt: Date.now() })
    }, LOCAL_WRITE_MS)
    clearTimeout(timers.current.debounce)
    timers.current.debounce = setTimeout(() => {
      putPending(key, { document, baseRevision: base.current, savedAt: Date.now() }).then(saveNow)
    }, DEBOUNCE_MS)
  }, [enabled, key, saveNow, set])

  // Leaving the page: write the local copy at once, then try the server.
  const flush = useCallback(async () => {
    clearTimeout(timers.current.debounce)
    clearTimeout(timers.current.local)
    if (!latest.current || latest.current.version <= savedVersion.current) return true
    await putPending(key, { document: latest.current.document, baseRevision: base.current, savedAt: Date.now() })
    return saveNow()
  }, [key, saveNow])

  // Periodic attempt, and when the connection comes back.
  useEffect(() => {
    if (!enabled) return undefined
    const attempt = () => {
      if (latest.current && latest.current.version > savedVersion.current && !inFlight.current) saveNow()
    }
    const loop = setInterval(attempt, PERIODIC_MS)
    const onOnline = () => attempt()
    const onOffline = () => {
      if (latest.current && latest.current.version > savedVersion.current) set(SAVE_STATE.OFFLINE)
    }
    window.addEventListener("online", onOnline)
    window.addEventListener("offline", onOffline)
    return () => {
      clearInterval(loop)
      window.removeEventListener("online", onOnline)
      window.removeEventListener("offline", onOffline)
    }
  }, [enabled, saveNow, set])

  // Ink typed before the refresh/crash that the server never confirmed.
  const recover = useCallback(async () => {
    const pending = await getPending(key)
    if (!pending) return null
    if (pending.baseRevision === base.current) return { document: pending.document, stale: false }
    return { document: pending.document, stale: true, baseRevision: pending.baseRevision }
  }, [key])

  // After a conflict the doctor chose to keep their own version: save it over the server's.
  const overwriteWith = useCallback(async (serverRevision, document) => {
    base.current = serverRevision
    setConflict(null)
    markDirty(document)
    return saveNow()
  }, [markDirty, saveNow])

  const adoptServerVersion = useCallback(async (serverRevision) => {
    base.current = serverRevision
    latest.current = null
    await deletePending(key)
    setConflict(null)
    set(SAVE_STATE.SAVED)
  }, [key, set])

  useEffect(() => {
    alive.current = true
    const pendingTimers = timers.current
    return () => {
      alive.current = false
      clearTimeout(pendingTimers.debounce)
      clearTimeout(pendingTimers.local)
      clearTimeout(pendingTimers.retry)
    }
  }, [])

  return { state, lastSavedAt, conflict, markDirty, flush, saveNow, recover, overwriteWith, adoptServerVersion, revision: base }
}
