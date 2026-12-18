import React, { act } from "react"
import { createRoot } from "react-dom/client"
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest"

// D-05: the portal had no place for a patient's own vitals, signed consultation
// summaries and blood-request status. The server returns only the patient's
// own, released rows; the page shows them read-only and says plainly when a
// section could not be loaded, instead of claiming there is nothing.
const mocks = vi.hoisted(() => ({ vitals: null, consultations: null, bloodRequests: null }))

vi.mock("../hooks/useRefreshTick.js", () => ({ useRefreshTick: () => 0 }))
vi.mock("../services/api.js", () => ({
  default: {
    patientRecords: {
      vitals: (...args) => mocks.vitals(...args),
      consultations: (...args) => mocks.consultations(...args),
      bloodRequests: (...args) => mocks.bloodRequests(...args),
    },
  },
}))

import { LanguageProvider } from "../assets/context/LanguageProvider.jsx"
import PatientHealthRecords from "../pages/patient/PatientHealthRecords.jsx"

globalThis.IS_REACT_ACT_ENVIRONMENT = true

let host
let root
const flush = () => act(() => new Promise((resolve) => setTimeout(resolve, 0)))
const text = () => document.body.textContent

beforeEach(() => {
  host = document.createElement("div")
  document.body.appendChild(host)
  root = createRoot(host)
  mocks.vitals = vi.fn().mockResolvedValue({ results: [] })
  mocks.consultations = vi.fn().mockResolvedValue({ results: [] })
  mocks.bloodRequests = vi.fn().mockResolvedValue({ results: [] })
})
afterEach(() => {
  act(() => root.unmount())
  host.remove()
  vi.restoreAllMocks()
})

async function render() {
  await act(async () => { root.render(<LanguageProvider><PatientHealthRecords /></LanguageProvider>) })
  await flush()
}

describe("Patient portal: my health records", () => {
  it("shows the patient's vitals, consultation summary and blood request", async () => {
    mocks.vitals = vi.fn().mockResolvedValue({ results: [
      { id: 1, recorded_at: "2026-12-01T10:00:00Z", hospital_name: "Demo Hospital", systolic_bp: 118, diastolic_bp: 76, heart_rate: 72, temperature: "37.80", spo2: 98 },
    ] })
    mocks.consultations = vi.fn().mockResolvedValue({ results: [
      { id: 2, signed_at: "2026-12-01T11:00:00Z", doctor_name: "Meera Nair", hospital_name: "Demo Hospital",
        chief_complaint: "Fever", assessment: "Viral fever", plan: "Rest and fluids", examination: "", diagnoses: ["Viral fever"] },
    ] })
    mocks.bloodRequests = vi.fn().mockResolvedValue({ results: [
      { id: 3, created_at: "2026-12-02T09:00:00Z", hospital_name: "Demo Hospital", blood_group: "O+", component: "Whole Blood", units: 2, status: "Approved" },
    ] })
    await render()

    expect(text()).toContain("118/76")
    expect(text()).toContain("98")
    expect(text()).toContain("Meera Nair")
    expect(text()).toContain("Rest and fluids")
    expect(text()).toContain("Viral fever")
    expect(text()).toContain("O+")
    expect(text()).toContain("Whole Blood")
    expect(text()).toContain("Approved")
  })

  it("says so plainly when there is nothing recorded", async () => {
    await render()

    expect(text()).toContain("No vitals recorded yet")
    expect(text()).toContain("No consultation summaries yet")
    expect(text()).toContain("No blood requests")
  })

  it("never shows 'nothing' for a section that could not be loaded", async () => {
    mocks.vitals = vi.fn().mockRejectedValue(new Error("boom"))
    mocks.consultations = vi.fn().mockResolvedValue({ results: [
      { id: 2, signed_at: "2026-12-01T11:00:00Z", doctor_name: "Meera Nair", assessment: "Viral fever", plan: "", diagnoses: [] },
    ] })
    await render()

    expect(text()).toContain("Vitals could not be loaded.")
    expect(text()).not.toContain("No vitals recorded yet")
    // The other sections are unaffected.
    expect(text()).toContain("Viral fever")
    expect(text()).toContain("No blood requests")
  })

  it("does not display clinical blood-bank details", async () => {
    mocks.bloodRequests = vi.fn().mockResolvedValue({ results: [
      { id: 3, created_at: "2026-12-02T09:00:00Z", blood_group: "O+", component: "Whole Blood", units: 1, status: "Requested",
        indication: "Confidential clinical reason", crossmatch_result: "Compatible" },
    ] })
    await render()

    expect(text()).not.toContain("Confidential")
    expect(text()).not.toContain("Compatible")
  })
})
