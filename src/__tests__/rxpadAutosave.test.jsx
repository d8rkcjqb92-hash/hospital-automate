import React, { act } from "react"
import { createRoot } from "react-dom/client"
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest"

globalThis.IS_REACT_ACT_ENVIRONMENT = true
vi.mock("../services/api.js", () => ({ default: { rxpad: { savePage: vi.fn() } } }))

import api from "../services/api.js"
import { DEBOUNCE_MS, PERIODIC_MS, SAVE_STATE, usePageAutosave } from "../components/prescriptionPad/usePageAutosave.js"
import { deletePending, pendingKey } from "../components/prescriptionPad/localStore.js"

const doc = (n) => ({ schema: 1, width: 794, height: 1123, strokes: Array.from({ length: n }, (_, i) => ({ id: `s${i}` })) })
let latest
let root
let host

function Harness({ rx = 1, page = "p1", revision = 0 }) {
  latest = usePageAutosave({ prescriptionId: rx, pageId: page, revision, enabled: true })
  return null
}
const mount = (props) => {
  host = document.createElement("div")
  root = createRoot(host)
  act(() => root.render(<Harness {...props} />))
}
const tick = (ms) => act(async () => { await vi.advanceTimersByTimeAsync(ms) })

beforeEach(async () => {
  vi.useFakeTimers()
  api.rxpad.savePage.mockReset()
  await deletePending(pendingKey(1, "p1"))
})
afterEach(() => {
  act(() => root.unmount())
  vi.useRealTimers()
})

describe("page autosave", () => {
  it("saves after the debounce and says Saved only once the server confirmed", async () => {
    let resolve
    api.rxpad.savePage.mockReturnValue(new Promise((r) => { resolve = r }))
    mount()
    act(() => latest.markDirty(doc(1)))
    expect(latest.state).toBe(SAVE_STATE.UNSAVED)
    await tick(DEBOUNCE_MS + 10)
    expect(api.rxpad.savePage).toHaveBeenCalledWith(1, "p1", 0, doc(1))
    expect(latest.state).toBe(SAVE_STATE.SAVING)
    await act(async () => resolve({ revision: 1, saved_at: new Date().toISOString() }))
    expect(latest.state).toBe(SAVE_STATE.SAVED)
  })

  it("coalesces a burst of strokes into one request with the newest ink", async () => {
    api.rxpad.savePage.mockResolvedValue({ revision: 1 })
    mount()
    act(() => latest.markDirty(doc(1)))
    await tick(400)
    act(() => latest.markDirty(doc(2)))
    await tick(DEBOUNCE_MS + 10)
    expect(api.rxpad.savePage).toHaveBeenCalledTimes(1)
    expect(api.rxpad.savePage.mock.calls[0][3].strokes).toHaveLength(2)
  })

  it("a network failure shows Offline, keeps the ink locally and retries until it saves", async () => {
    const offline = Object.assign(new Error("Cannot reach the server"), { isNetworkError: true })
    api.rxpad.savePage.mockRejectedValueOnce(offline).mockResolvedValue({ revision: 1 })
    mount()
    act(() => latest.markDirty(doc(3)))
    await tick(DEBOUNCE_MS + 10)
    expect(latest.state).toBe(SAVE_STATE.OFFLINE)
    const recovered = await latest.recover()
    expect(recovered.document.strokes).toHaveLength(3)
    await tick(PERIODIC_MS + 10)
    expect(api.rxpad.savePage).toHaveBeenCalledTimes(2)
    expect(latest.state).toBe(SAVE_STATE.SAVED)
    expect(await latest.recover()).toBeNull()
  })

  it("a server error shows Save failed, and Retry saves", async () => {
    api.rxpad.savePage.mockRejectedValueOnce(Object.assign(new Error("boom"), { status: 500 })).mockResolvedValue({ revision: 1 })
    mount()
    act(() => latest.markDirty(doc(1)))
    await tick(DEBOUNCE_MS + 10)
    expect(latest.state).toBe(SAVE_STATE.FAILED)
    await act(async () => { await latest.saveNow() })
    expect(latest.state).toBe(SAVE_STATE.SAVED)
  })

  it("ink drawn while a save is in flight is saved next, with the new revision", async () => {
    let first
    api.rxpad.savePage.mockImplementationOnce(() => new Promise((r) => { first = r })).mockResolvedValue({ revision: 2 })
    mount()
    act(() => latest.markDirty(doc(1)))
    await tick(DEBOUNCE_MS + 10)
    act(() => latest.markDirty(doc(2)))
    await act(async () => first({ revision: 1 }))
    await tick(DEBOUNCE_MS + 10)
    expect(api.rxpad.savePage.mock.calls[1].slice(2, 3)).toEqual([1])
    expect(latest.state).toBe(SAVE_STATE.SAVED)
  })

  it("recovers unsaved ink after a refresh", async () => {
    api.rxpad.savePage.mockRejectedValue(Object.assign(new Error("down"), { isNetworkError: true }))
    mount()
    act(() => latest.markDirty(doc(4)))
    await tick(DEBOUNCE_MS + 10)
    act(() => root.unmount())
    mount()
    const found = await latest.recover()
    expect(found.stale).toBe(false)
    expect(found.document.strokes).toHaveLength(4)
  })

  it("flags a stale local copy when the server moved on", async () => {
    api.rxpad.savePage.mockRejectedValue(Object.assign(new Error("down"), { isNetworkError: true }))
    mount({ revision: 0 })
    act(() => latest.markDirty(doc(2)))
    await tick(DEBOUNCE_MS + 10)
    act(() => root.unmount())
    mount({ revision: 5 })
    expect((await latest.recover()).stale).toBe(true)
  })

  it("a conflict is surfaced, never overwritten silently", async () => {
    api.rxpad.savePage.mockRejectedValue(Object.assign(new Error("conflict"), {
      status: 409, body: { details: { code: "conflict", reason: "stale_revision", server_revision: "7", message: "elsewhere" } },
    }))
    mount()
    act(() => latest.markDirty(doc(1)))
    await tick(DEBOUNCE_MS + 10)
    expect(latest.state).toBe(SAVE_STATE.CONFLICT)
    expect(latest.conflict.serverRevision).toBe(7)
    api.rxpad.savePage.mockResolvedValue({ revision: 8 })
    await act(async () => { await latest.overwriteWith(7, doc(1)) })
    expect(api.rxpad.savePage).toHaveBeenLastCalledWith(1, "p1", 7, doc(1))
  })

  it("flush saves immediately before leaving a page", async () => {
    api.rxpad.savePage.mockResolvedValue({ revision: 1 })
    mount()
    act(() => latest.markDirty(doc(1)))
    let ok
    await act(async () => { ok = await latest.flush() })
    expect(ok).toBe(true)
    expect(api.rxpad.savePage).toHaveBeenCalledTimes(1)
  })
})
