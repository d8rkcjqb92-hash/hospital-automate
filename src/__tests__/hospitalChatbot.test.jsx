import React, { act } from "react"
import { createRoot } from "react-dom/client"
import { afterEach, beforeAll, beforeEach, describe, expect, it, vi } from "vitest"
import { useLanguage } from "../assets/context/LanguageContext.jsx"
import { LanguageProvider } from "../assets/context/LanguageProvider.jsx"
import { loadHindiPages } from "../assets/i18n/loadHindiPages.js"
import HospitalChatbot from "../components/chatbot/HospitalChatbot.jsx"
import api from "../services/api.js"

globalThis.IS_REACT_ACT_ENVIRONMENT = true

const BILLING_QUESTION = "What is my current billing status?"

describe("HospitalChatbot", () => {
  let root
  let host

  beforeEach(() => {
    // jsdom does not implement scrollIntoView.
    Element.prototype.scrollIntoView = vi.fn()
    localStorage.setItem("selectedHospital", JSON.stringify({ id: 4, name: "City Care" }))
    host = document.createElement("div")
    document.body.appendChild(host)
    root = createRoot(host)
    act(() => root.render(<HospitalChatbot />))
    act(() => host.querySelector('button[aria-label="Open AI assistant"]').click())
  })

  afterEach(() => {
    act(() => root.unmount())
    host.remove()
    localStorage.clear()
    delete Element.prototype.scrollIntoView
    vi.restoreAllMocks()
  })

  async function askBilling() {
    const button = [...host.querySelectorAll("button")].find((b) => b.textContent.includes(BILLING_QUESTION))
    await act(async () => button.click())
  }

  it("sends the question with the selected hospital and shows the reply on separate lines", async () => {
    const reply = "Your recent invoices:\n- Invoice #INV-77"
    const chat = vi.spyOn(api.chatbot, "chat").mockResolvedValue({ reply, conversation_id: "c1" })

    await askBilling()

    expect(chat).toHaveBeenCalledWith({ message: BILLING_QUESTION, hospital_id: 4, language: "en" })
    const bubble = [...host.querySelectorAll("*")].find((el) => el.children.length === 0 && el.textContent === reply)
    expect(bubble).toBeTruthy()
    expect(bubble.closest(".whitespace-pre-line")).toBeTruthy()
  })

  it.each([
    ["asks the user to sign in on 401", { status: 401 }, "Please sign in to use the AI assistant."],
    ["says the server is unreachable when the backend is down", { status: 502, isNetworkError: true }, "I can't reach the hospital server right now."],
    ["shows the server's own message otherwise", { status: 400 }, "Please select a hospital first"],
  ])("%s", async (_name, fields, expected) => {
    const error = Object.assign(new Error("Please select a hospital first, then ask again."), fields)
    vi.spyOn(api.chatbot, "chat").mockRejectedValue(error)

    await askBilling()

    expect(host.textContent).toContain(expected)
  })
})

describe("HospitalChatbot language", () => {
  let root
  let host

  beforeAll(() => loadHindiPages())

  // Stands in for the header's English/हिंदी switch.
  function LanguageSwitch() {
    const { setLanguage } = useLanguage()
    return (
      <>
        <button id="en" onClick={() => setLanguage("en")}>EN</button>
        <button id="hi" onClick={() => setLanguage("hi")}>HI</button>
      </>
    )
  }

  beforeEach(() => {
    Element.prototype.scrollIntoView = vi.fn()
    host = document.createElement("div")
    document.body.appendChild(host)
    root = createRoot(host)
    act(() => root.render(<LanguageProvider><LanguageSwitch /><HospitalChatbot /></LanguageProvider>))
    act(() => host.querySelector('button[aria-label="Open AI assistant"]').click())
  })

  afterEach(() => {
    act(() => root.unmount())
    host.remove()
    localStorage.clear()
    delete Element.prototype.scrollIntoView
    vi.restoreAllMocks()
  })

  const click = (selector) => act(async () => host.querySelector(selector).click())
  const ask = (question) =>
    act(async () => [...host.querySelectorAll("button")].find((b) => b.textContent === question).click())

  it("turns the open chat Hindi when the header switches to Hindi, and back", async () => {
    await click("#hi")
    expect(host.textContent).toContain("नमस्ते! हॉस्पिटल ऑटोमेट में आपका स्वागत है।")
    expect(host.querySelector("input").placeholder).toBe("अपने अस्पताल के बारे में कुछ भी पूछें…")

    await click("#en")
    expect(host.textContent).toContain("Hello! Welcome to Hospital Automate.")
  })

  it("asks the server for Hindi replies in Hindi mode", async () => {
    const chat = vi.spyOn(api.chatbot, "chat").mockResolvedValue({ reply: "कोई बिल नहीं", conversation_id: "c1" })

    await click("#hi")
    await ask("मेरे बिल की स्थिति क्या है?")

    expect(chat).toHaveBeenCalledWith({ message: "मेरे बिल की स्थिति क्या है?", language: "hi" })
    expect(host.textContent).toContain("कोई बिल नहीं")
  })

  it("shows errors in Hindi in Hindi mode", async () => {
    vi.spyOn(api.chatbot, "chat").mockRejectedValue(Object.assign(new Error("x"), { status: 401 }))

    await click("#hi")
    await ask("मेरे बिल की स्थिति क्या है?")

    expect(host.textContent).toContain("कृपया साइन इन करें")
  })
})
