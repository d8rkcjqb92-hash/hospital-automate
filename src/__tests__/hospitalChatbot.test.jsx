import React, { act } from "react"
import { createRoot } from "react-dom/client"
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest"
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

    expect(chat).toHaveBeenCalledWith({ message: BILLING_QUESTION, hospital_id: 4 })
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
