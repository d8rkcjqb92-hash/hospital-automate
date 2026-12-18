// The chat's stream over fetch(): bytes to events, headers, session renewal, broken connections.
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest"
import api from "../services/api.js"
import { readEventStream } from "../services/eventStream.js"

const encoder = new TextEncoder()
const bodyOf = (...pieces) => new ReadableStream({
  start(controller) {
    for (const piece of pieces) controller.enqueue(typeof piece === "string" ? encoder.encode(piece) : piece)
    controller.close()
  },
})
const eventsOf = async (...pieces) => {
  const events = []
  await readEventStream(bodyOf(...pieces), (kind, data) => events.push([kind, data]))
  return events
}

describe("readEventStream", () => {
  it("reads events cut anywhere, even inside a Hindi letter", async () => {
    const bytes = encoder.encode('event: delta\ndata: {"text": "नमस्ते\\nजी"}\n\nevent: done\ndata: {"status": "completed"}\n\n')
    const oneByOne = [...bytes].map((byte) => Uint8Array.of(byte))
    expect(await eventsOf(...oneByOne)).toEqual([["delta", { text: "नमस्ते\nजी" }], ["done", { status: "completed" }]])
  })

  it("skips heartbeats and an unfinished last frame", async () => {
    expect(await eventsOf(": ping\n\n", 'event: delta\r\ndata: {"text": "a"}\r\n\r\n', "event: del")).toEqual([["delta", { text: "a" }]])
  })
})

describe("api.chatbot.stream", () => {
  const json = (data, status = 200) => new Response(JSON.stringify(data), { status, headers: { "Content-Type": "application/json" } })
  const events = (body) => new Response(body, { headers: { "Content-Type": "text/event-stream; charset=utf-8" } })
  const ONE = 'event: delta\ndata: {"text": "Hi"}\n\n'
  let streamAnswers

  beforeEach(() => {
    localStorage.setItem("hms_session", "1")
    localStorage.setItem("selectedHospital", JSON.stringify({ id: 4 }))
    vi.stubGlobal("fetch", vi.fn(async (url) => {
      if (url.endsWith("/auth/csrf/")) return json({ csrfToken: "token" })
      if (url.endsWith("/auth/token/refresh/")) return json({})
      return streamAnswers.shift()
    }))
  })
  afterEach(() => {
    vi.unstubAllGlobals()
    vi.useRealTimers()
    localStorage.clear()
  })
  const streamCalls = () => fetch.mock.calls.filter(([url]) => url.endsWith("/chatbot/chat/stream/"))

  it("sends the hospital, CSRF token and cookie session", async () => {
    streamAnswers = [events(bodyOf(ONE))]
    const onEvent = vi.fn()
    await api.chatbot.stream({ message: "Hello" }, onEvent)
    const [, init] = streamCalls()[0]
    expect(init.headers).toMatchObject({ "X-Hospital-ID": "4", "X-CSRFToken": "token", "X-Auth-Mode": "cookie", Accept: "text/event-stream" })
    expect(init.credentials).toBe("include")
    expect(onEvent).toHaveBeenCalledWith("delta", { text: "Hi" })
  })

  it("renews an expired session once and asks again", async () => {
    streamAnswers = [json({ detail: "expired" }, 401), events(bodyOf(ONE))]
    const onEvent = vi.fn()
    await api.chatbot.stream({ message: "Hello" }, onEvent)
    expect(streamCalls()).toHaveLength(2)
    expect(onEvent).toHaveBeenCalledTimes(1)
  })

  it("reports a refusal before the stream like any other request", async () => {
    streamAnswers = [json({ error: true, message: "Too many questions." }, 429)]
    await expect(api.chatbot.stream({ message: "Hello" }, vi.fn())).rejects.toMatchObject({ status: 429, message: "Too many questions." })
  })

  it("rejects when the connection breaks part-way", async () => {
    const broken = new ReadableStream({
      pull(controller) {
        controller.error(new TypeError("network"))
      },
    })
    streamAnswers = [events(broken)]
    await expect(api.chatbot.stream({ message: "Hello" }, vi.fn())).rejects.toMatchObject({ isNetworkError: true })
  })

  it("gives up on a connection that stays silent", async () => {
    vi.useFakeTimers()
    fetch.mockImplementation((url, init) => (url.endsWith("/auth/csrf/")
      ? Promise.resolve(json({ csrfToken: "token" }))
      : new Promise((_, reject) => init.signal.addEventListener("abort", () => reject(new DOMException("x", "AbortError"))))))
    const asked = expect(api.chatbot.stream({ message: "Hello" }, vi.fn())).rejects.toMatchObject({ isNetworkError: true })
    await vi.advanceTimersByTimeAsync(31000)
    await asked
  })
})
