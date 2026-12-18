import React, { act } from "react"
import { createRoot } from "react-dom/client"
import { MemoryRouter } from "react-router-dom"
import { afterEach, beforeAll, beforeEach, describe, expect, it, vi } from "vitest"
import { useLanguage } from "../assets/context/LanguageContext.jsx"
import { LanguageProvider } from "../assets/context/LanguageProvider.jsx"
import { RoleContext } from "../assets/context/RoleContext.jsx"
import { loadHindiPages } from "../assets/i18n/loadHindiPages.js"
import HospitalChatbot from "../components/chatbot/HospitalChatbot.jsx"
import api from "../services/api.js"

globalThis.IS_REACT_ACT_ENVIRONMENT = true

const BILLING_QUESTION = "What is my current billing status?"
const UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/
const start = (intent = "UNKNOWN") => ["start", { conversation_id: "c1", generation_id: "g1", intent }]
const done = (reply, extra = {}) =>
  ["done", { status: "completed", message_id: 2, reply, suggested_questions: [], generation_id: "g1", ...extra }]

let root
let host

/** Answers each question with the next script: events to send, then an optional error to throw. */
function streamAnswers(...scripts) {
  let call = 0
  return vi.spyOn(api.chatbot, "stream").mockImplementation(async (_body, onEvent) => {
    const script = scripts[Math.min(call++, scripts.length - 1)]
    for (const step of script) {
      if (step instanceof Error) throw step
      onEvent(...step)
    }
  })
}

/** A reply the test writes piece by piece. */
function openStream() {
  const stream = {}
  vi.spyOn(api.chatbot, "stream").mockImplementation((body, onEvent, signal) => new Promise((resolve, reject) => {
    Object.assign(stream, {
      body, signal,
      send: (...event) => act(async () => onEvent(...event)),
      end: () => act(async () => resolve()),
      fail: (error) => act(async () => reject(error)),
    })
    signal.addEventListener("abort", () => reject(Object.assign(new Error("aborted"), { isNetworkError: true })))
  }))
  return stream
}

const failure = (fields, message = "x") => Object.assign(new Error(message), fields)
const button = (name) =>
  [...document.querySelectorAll("button")].find((b) => b.getAttribute("aria-label") === name || b.textContent === name)
const click = (name) => act(async () => button(name).click())
const input = () => host.querySelector('[role="dialog"] textarea')

async function type(text) {
  await act(async () => {
    Object.getOwnPropertyDescriptor(HTMLTextAreaElement.prototype, "value").set.call(input(), text)
    input().dispatchEvent(new Event("input", { bubbles: true }))
  })
}

async function render(element = <HospitalChatbot audience="patient" />, { open = true } = {}) {
  host = document.createElement("div")
  document.body.appendChild(host)
  root = createRoot(host)
  act(() => root.render(<MemoryRouter>{element}</MemoryRouter>))
  if (open) await click("Open AI assistant")
}

beforeEach(() => {
  localStorage.setItem("selectedHospital", JSON.stringify({ id: 4, name: "City Care" }))
  vi.spyOn(api.chatbot, "status").mockResolvedValue({ enabled: true, disclaimer: "Not medical advice." })
  vi.spyOn(api.chatbot, "conversations").mockResolvedValue({ conversations: [], has_more: false })
})

afterEach(() => {
  act(() => root.unmount())
  host.remove()
  localStorage.clear()
  sessionStorage.clear()
  vi.restoreAllMocks()
})

describe("asking", () => {
  it("sends the question with the selected hospital and shows the reply on separate lines", async () => {
    const reply = "Your recent invoices:\n- Invoice #INV-77"
    const stream = streamAnswers([start(), ["delta", { text: reply }], done(reply)])
    await render()
    await click(BILLING_QUESTION)

    expect(stream.mock.calls[0][0]).toEqual({
      message: BILLING_QUESTION, hospital_id: 4, language: "en", client_request_id: expect.stringMatching(UUID),
    })
    const bubble = [...host.querySelectorAll("p")].find((el) => el.textContent === reply && !el.matches(".sr-only"))
    expect(bubble.className).toContain("whitespace-pre-line")
  })

  it("continues the same conversation with the next question", async () => {
    const stream = streamAnswers([start(), done("One")], [start(), done("Two")])
    await render()
    await click(BILLING_QUESTION)
    await type("And last month?")
    await click("Send message")
    expect(stream.mock.calls[1][0]).toMatchObject({ message: "And last month?", conversation_id: "c1" })
    expect(input().value).toBe("")
  })

  it("shows the text while the reply is still being written", async () => {
    const stream = openStream()
    await render()
    await click(BILLING_QUESTION)
    expect(host.querySelector('[aria-label="AI is typing"]')).toBeTruthy()

    await stream.send(...start())
    await stream.send("delta", { text: "Your bill " })
    expect(host.textContent).toContain("Your bill ")
    expect(host.querySelector('[aria-label="AI is typing"]')).toBeFalsy()
    expect(button("Stop reply")).toBeTruthy()

    await stream.send("delta", { text: "is paid." })
    await stream.send(...done("Your bill is paid."))
    await stream.end()
    expect(host.textContent).toContain("Your bill is paid.")
    expect(button("Send message")).toBeTruthy()
  })

  it("replaces text the server withdraws", async () => {
    streamAnswers([start(), ["delta", { text: "Take 500mg" }], ["replace", { text: "Please ask a doctor." }], done("Please ask a doctor.")])
    await render()
    await click(BILLING_QUESTION)
    expect(host.textContent).not.toContain("Take 500mg")
    expect(host.textContent).toContain("Please ask a doctor.")
  })

  it("offers the server's follow-up questions and sends the one chosen", async () => {
    const stream = streamAnswers([start(), done("One", { suggested_questions: ["Show my prescriptions"] })], [start(), done("Two")])
    await render()
    await click(BILLING_QUESTION)
    await click("Show my prescriptions")
    expect(stream.mock.calls[1][0].message).toBe("Show my prescriptions")
    expect(button("Show my prescriptions")).toBeFalsy()
  })

  it("uses the plain endpoint when the server cannot stream", async () => {
    streamAnswers([failure({ status: 404 })])
    const chat = vi.spyOn(api.chatbot, "chat").mockResolvedValue({ reply: "Plain reply", conversation_id: "c1", intent: "UNKNOWN" })
    await render()
    await click(BILLING_QUESTION)
    expect(chat).toHaveBeenCalledTimes(1)
    expect(host.textContent).toContain("Plain reply")
  })
})

describe("stopping and failing", () => {
  it("asks the server to stop and keeps what was written", async () => {
    const stop = vi.spyOn(api.chatbot, "stop").mockResolvedValue({ status: "stopping" })
    const stream = openStream()
    await render()
    await click(BILLING_QUESTION)
    await stream.send(...start())
    await stream.send("delta", { text: "Half a reply" })
    await click("Stop reply")
    expect(stop).toHaveBeenCalledWith("g1")
    await stream.send(...done("Half a reply", { status: "stopped" }))
    await stream.end()
    expect(host.textContent).toContain("Half a reply")
    expect(host.textContent).toContain("You stopped this reply.")
  })

  it("stops a question the server has not begun to answer", async () => {
    const stream = openStream()
    await render()
    await click(BILLING_QUESTION)
    await click("Stop reply")
    expect(stream.signal.aborted).toBe(true)
    expect(host.textContent).toContain("You stopped this reply.")
  })

  it("marks a reply that was cut off, and retries with the same request id", async () => {
    vi.spyOn(api.chatbot, "generation").mockResolvedValue({ status: "interrupted", message: null })
    const stream = streamAnswers(
      [start(), ["delta", { text: "Half" }], failure({ isNetworkError: true })],
      [start(), ["delta", { text: "Whole" }], done("Whole")],
    )
    await render()
    await click(BILLING_QUESTION)
    expect(host.textContent).toContain("This reply was cut off before it was finished.")

    await click("Try again")
    expect(stream.mock.calls[1][0].client_request_id).toBe(stream.mock.calls[0][0].client_request_id)
    expect(host.textContent).toContain("Whole")
    expect(host.textContent).not.toContain("Half")
    expect(host.textContent).not.toContain("cut off")
  })

  it("fetches the finished reply when only the connection was lost", async () => {
    vi.spyOn(api.chatbot, "generation").mockResolvedValue({ status: "completed", message: { content: "The whole reply" } })
    streamAnswers([start(), ["delta", { text: "The wh" }], failure({ isNetworkError: true })])
    await render()
    await click(BILLING_QUESTION)
    expect(host.textContent).toContain("The whole reply")
    expect(button("Try again")).toBeFalsy()
  })

  it.each([
    ["asks the user to sign in on 401", { status: 401 }, "Please sign in to use the AI assistant."],
    ["says the server is unreachable when the backend is down", { status: 502, isNetworkError: true }, "I can't reach the hospital server right now."],
    ["shows the server's own message otherwise", { status: 400 }, "Please select a hospital first"],
    ["shows why access was refused", { status: 403 }, "Please select a hospital first"],
  ])("%s", async (_name, fields, expected) => {
    streamAnswers([failure(fields, "Please select a hospital first, then ask again.")])
    await render()
    await click(BILLING_QUESTION)
    expect(host.textContent).toContain(expected)
    expect(button("Try again")).toBeTruthy()
  })

  it("drops the text when access ends part-way", async () => {
    streamAnswers([start(), ["delta", { text: "Private" }], ["error", { code: "access_lost", message: "No access." }]])
    await render()
    await click(BILLING_QUESTION)
    expect(host.textContent).not.toContain("Private")
    expect(host.textContent).toContain("No access.")
  })
})

describe("keeping the conversation", () => {
  it("survives minimizing and closing, draft included, and a reply goes on meanwhile", async () => {
    const stream = openStream()
    await render()
    await click(BILLING_QUESTION)
    await type("my next question")
    await stream.send(...start())
    await click("Minimize chat")
    expect(host.querySelector('[role="dialog"]')).toBeFalsy()
    await stream.send("delta", { text: "Written while minimized" })
    await click("Expand Hospital Automate AI chat")
    expect(host.textContent).toContain("Written while minimized")
    expect(input().value).toBe("my next question")

    await click("Close chat")
    await click("Open AI assistant")
    expect(host.textContent).toContain("Written while minimized")
  })

  it("reopens the conversation from the server after a page reload, storing only its id", async () => {
    streamAnswers([start(), done("Private reply")])
    await render()
    await click(BILLING_QUESTION)
    expect(JSON.stringify({ ...sessionStorage })).not.toContain("Private")
    act(() => root.unmount())
    host.remove()

    const conversation = vi.spyOn(api.chatbot, "conversation").mockResolvedValue({
      has_more: false,
      messages: [
        { id: 1, role: "user", content: "Old question", intent: "UNKNOWN", status: "complete", created_at: "2026-12-16T10:00:00Z" },
        { id: 2, role: "assistant", content: "Old reply", intent: "", status: "complete", created_at: "2026-12-16T10:00:01Z" },
      ],
    })
    await render()
    expect(conversation).toHaveBeenCalledWith("c1")
    expect(host.textContent).toContain("Old reply")
  })

  it("forgets everything at sign-out", async () => {
    streamAnswers([start(), done("Private reply")])
    await render()
    await click(BILLING_QUESTION)
    await act(async () => window.dispatchEvent(new Event("auth:logout")))
    expect(host.textContent).not.toContain("Private reply")
    expect(sessionStorage.getItem("hms_chat")).toBeNull()
  })

  it("starts a new chat without the old conversation", async () => {
    const stream = streamAnswers([start(), done("One")], [start(), done("Two")])
    await render()
    await click(BILLING_QUESTION)
    await click("New chat")
    expect(host.textContent).not.toContain("One")
    await click(BILLING_QUESTION)
    expect(stream.mock.calls[1][0].conversation_id).toBeUndefined()
  })

  it("does not mix a late reply into the chat opened after it", async () => {
    const stream = openStream()
    await render()
    await click(BILLING_QUESTION)
    await stream.send(...start())
    await click("New chat")
    await stream.send("delta", { text: "Late text" })
    await stream.send(...done("Late text"))
    await stream.end()
    expect(host.textContent).not.toContain("Late text")
    expect(stream.signal.aborted).toBe(false)
  })
})

describe("history", () => {
  const item = { id: "c7", title: "Bills in May", updated_at: "2026-05-02T10:00:00Z", last_message: "Paid", message_count: 2 }

  beforeEach(() => {
    vi.spyOn(api.chatbot, "conversations").mockResolvedValue({ conversations: [item], has_more: false })
    vi.useFakeTimers({ shouldAdvanceTime: true })
  })
  afterEach(() => vi.useRealTimers())
  const settle = () => act(async () => vi.advanceTimersByTimeAsync(400))

  it("lists, searches and opens earlier chats", async () => {
    const conversation = vi.spyOn(api.chatbot, "conversation").mockResolvedValue({
      has_more: true,
      messages: [{ id: 5, role: "assistant", content: "May is paid", intent: "", status: "complete", created_at: "2026-05-02T10:00:00Z" }],
    })
    await render()
    await click("Chat history")
    await settle()
    const search = host.querySelector('input[type="search"]')
    await act(async () => {
      Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, "value").set.call(search, "bill")
      search.dispatchEvent(new Event("input", { bubbles: true }))
    })
    await settle()
    expect(api.chatbot.conversations).toHaveBeenLastCalledWith({ search: "bill", page: 1 })

    await act(async () => [...host.querySelectorAll("aside button")].find((b) => b.textContent.includes("Bills in May")).click())
    expect(host.textContent).toContain("May is paid")
    await click("Show earlier messages")
    expect(conversation).toHaveBeenLastCalledWith("c7", { before: 5 })
  })

  it("deletes only after a confirmation", async () => {
    const remove = vi.spyOn(api.chatbot, "deleteConversation").mockResolvedValue(null)
    await render()
    await click("Chat history")
    await settle()
    await click("Delete Bills in May")
    expect(remove).not.toHaveBeenCalled()
    await click("Delete")
    expect(remove).toHaveBeenCalledWith("c7")
    expect(host.textContent).not.toContain("Bills in May")
  })

  it("says so when the list cannot be loaded", async () => {
    api.chatbot.conversations.mockRejectedValue(failure({ isNetworkError: true }))
    await render()
    await click("Chat history")
    await settle()
    expect(host.querySelector("aside").textContent).toContain("I can't reach the hospital server right now.")
  })
})

describe("cards", () => {
  const row = {
    id: 9, hospital: 4, doctor: 2, doctor_name: "Dr. Demo", appointment_date: "2099-01-05", appointment_time: "10:30:00", status: "Scheduled",
  }

  it("shows the patient's appointments and cancels one after a confirmation", async () => {
    const list = vi.spyOn(api.appointments, "list").mockResolvedValue({ results: [row, { ...row, id: 10, doctor_name: "Dr. Past", status: "Completed" }] })
    const cancel = vi.spyOn(api.appointments, "selfCancel").mockResolvedValue({ ...row, status: "Cancelled" })
    streamAnswers([start("CHECK_APPOINTMENT"), done("You have one appointment.")])
    await render()
    await click(BILLING_QUESTION)
    expect(list).toHaveBeenCalledWith(4)
    expect(host.textContent).toContain("Dr. Demo")
    expect(host.textContent).not.toContain("Dr. Past")

    await click("Cancel appointment")
    expect(cancel).not.toHaveBeenCalled()
    await act(async () => [...document.querySelectorAll('[role="dialog"] button')].filter((b) => b.textContent === "Cancel appointment").at(-1).click())
    expect(cancel).toHaveBeenCalledWith(9, "")
    expect(host.textContent).toContain("Your appointment was cancelled.")
  })

  it("shows the patient's own details with this hospital's UHID", async () => {
    vi.spyOn(api.auth, "patientMe").mockResolvedValue({
      patient: { name: "Demo Patient", age: 41 }, hospitals: [{ id: 3, uhid: "OTHER-1" }, { id: 4, uhid: "CC-7" }],
    })
    streamAnswers([start("PATIENT_PROFILE"), done("Here you are.")])
    await render()
    await click(BILLING_QUESTION)
    expect(host.textContent).toContain("CC-7")
    expect(host.textContent).not.toContain("OTHER-1")
  })

  it("links staff only to pages their role may open", async () => {
    streamAnswers([start("BILLING_STATUS"), done("One")])
    const staff = (canView) => (
      <RoleContext.Provider value={{ canView }}><HospitalChatbot /></RoleContext.Provider>
    )
    await render(staff(() => false))
    await click("Show today's appointments")
    expect(host.querySelector('a[href="/billing"]')).toBeFalsy()
    act(() => root.render(<MemoryRouter>{staff((module) => module === "Billing")}</MemoryRouter>))
    expect(host.querySelector('a[href="/billing"]')).toBeTruthy()
  })

  it("gives the hospital's phone number to reach a person", async () => {
    vi.spyOn(api.hospitals, "directory").mockResolvedValue([{ id: 4, name: "City Care", phone: "+91 11 5550 100" }])
    await render()
    await click("Talk to a person")
    expect(host.querySelector('a[href="tel:+91115550100"]').textContent).toContain("+91 11 5550 100")
  })
})

describe("availability", () => {
  it("shows the online mark and the notice only when the server confirms them", async () => {
    await render()
    expect(host.querySelector('[aria-label="Online"]')).toBeTruthy()
    expect(host.textContent).toContain("Not medical advice.")
    await click("Close chat")
    api.chatbot.status.mockRejectedValue(failure({ status: 404 }))
    await click("Open AI assistant")
    expect(host.querySelector('[aria-label="Online"]')).toBeFalsy()
  })

  it("cannot be used while the assistant is switched off", async () => {
    api.chatbot.status.mockResolvedValue({ enabled: false })
    await render()
    expect(host.textContent).toContain("The assistant is switched off.")
    expect(button(BILLING_QUESTION)).toBeFalsy()
  })
})

describe("language", () => {
  beforeAll(() => loadHindiPages())

  // Stands in for the header's English/हिंदी switch.
  function LanguageSwitch() {
    const { setLanguage } = useLanguage()
    return (
      <>
        <button onClick={() => setLanguage("en")}>EN</button>
        <button onClick={() => setLanguage("hi")}>HI</button>
      </>
    )
  }
  const renderBoth = () =>
    render(<LanguageProvider><LanguageSwitch /><HospitalChatbot audience="patient" /></LanguageProvider>)
  const HINDI_BILLING = "मेरे बिल की स्थिति क्या है?"

  it("turns the open chat Hindi when the header switches to Hindi, and back", async () => {
    await renderBoth()
    await click("HI")
    expect(host.textContent).toContain("नमस्ते! हॉस्पिटल ऑटोमेट में आपका स्वागत है।")
    expect(input().placeholder).toBe("अपने अस्पताल के बारे में कुछ भी पूछें…")
    expect(button("पुरानी चैट")).toBeTruthy()

    await click("EN")
    expect(host.textContent).toContain("Hello! Welcome to Hospital Automate.")
  })

  it("asks the server for Hindi replies in Hindi mode", async () => {
    const stream = streamAnswers([start(), done("कोई बिल नहीं")])
    await renderBoth()
    await click("HI")
    await click(HINDI_BILLING)
    expect(stream.mock.calls[0][0]).toMatchObject({ message: HINDI_BILLING, language: "hi" })
    expect(host.textContent).toContain("कोई बिल नहीं")
  })

  it("shows errors in Hindi in Hindi mode", async () => {
    streamAnswers([failure({ status: 401 })])
    await renderBoth()
    await click("HI")
    await click(HINDI_BILLING)
    expect(host.textContent).toContain("कृपया साइन इन करें")
  })
})
