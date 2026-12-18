import React, { act } from "react"
import { createRoot } from "react-dom/client"
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest"

// D-05: a patient's own handwritten (pad) prescriptions had no place in the
// portal. The server only releases finished documents; the page shows them
// read-only and says so plainly when they cannot be loaded.
const mocks = vi.hoisted(() => ({ forPatient: null, pdf: null }))

vi.mock("../assets/context/AuthContext.jsx", () => ({
  useAuth: () => ({ patient: { id: 5, name: "Synthetic Patient" } }),
}))
vi.mock("../hooks/useRefreshTick.js", () => ({ useRefreshTick: () => 0 }))
vi.mock("../services/api.js", () => ({
  default: {
    clinical: { prescriptions: { list: vi.fn().mockResolvedValue([]) } },
    rxpad: {
      forPatient: (...args) => mocks.forPatient(...args),
      pdf: (...args) => mocks.pdf(...args),
    },
  },
}))

import { LanguageProvider } from "../assets/context/LanguageProvider.jsx"
import PatientPrescriptions from "../pages/patient/PatientPrescriptions.jsx"

globalThis.IS_REACT_ACT_ENVIRONMENT = true

let host
let root
const flush = () => act(() => new Promise((resolve) => setTimeout(resolve, 0)))

beforeEach(() => {
  host = document.createElement("div")
  document.body.appendChild(host)
  root = createRoot(host)
  globalThis.URL.createObjectURL = vi.fn(() => "blob:x")
  globalThis.URL.revokeObjectURL = vi.fn()
})
afterEach(() => {
  act(() => root.unmount())
  host.remove()
  vi.restoreAllMocks()
})

async function render() {
  await act(async () => { root.render(<LanguageProvider><PatientPrescriptions /></LanguageProvider>) })
  await flush()
}

describe("Patient portal: handwritten prescriptions", () => {
  it("lists the finished handwritten prescriptions of the patient", async () => {
    mocks.forPatient = vi.fn().mockResolvedValue({ results: [
      { id: 11, status: "Signed", doctor: "Meera Nair", created_at: "2026-12-01T10:00:00Z" },
    ] })
    await render()

    expect(mocks.forPatient).toHaveBeenCalledWith(5)
    expect(document.body.textContent).toContain("Handwritten prescriptions")
    expect(document.body.textContent).toContain("Meera Nair")
  })

  it("opens the PDF through the authenticated download", async () => {
    mocks.forPatient = vi.fn().mockResolvedValue({ results: [{ id: 11, status: "Signed", doctor: "Meera Nair", created_at: "2026-12-01T10:00:00Z" }] })
    mocks.pdf = vi.fn().mockResolvedValue(new Blob(["%PDF"], { type: "application/pdf" }))
    globalThis.open = vi.fn()
    await render()

    const button = [...document.body.querySelectorAll("button")].find((b) => /view pdf|download/i.test(b.textContent))
    await act(async () => button.click())
    await flush()

    expect(mocks.pdf.mock.calls[0][0]).toBe(11)
  })

  it("says so when there are none", async () => {
    mocks.forPatient = vi.fn().mockResolvedValue({ results: [] })
    await render()

    expect(document.body.textContent).toContain("No handwritten prescriptions yet")
  })

  it("says they could not be loaded instead of showing an empty list", async () => {
    mocks.forPatient = vi.fn().mockRejectedValue(new Error("Server unavailable"))
    await render()

    expect(document.body.textContent).toContain("Handwritten prescriptions could not be loaded")
    expect(document.body.textContent).not.toContain("No handwritten prescriptions yet")
  })
})
