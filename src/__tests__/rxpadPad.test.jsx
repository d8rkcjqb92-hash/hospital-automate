import React, { act } from "react"
import { createRoot } from "react-dom/client"
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest"

globalThis.IS_REACT_ACT_ENVIRONMENT = true

const role = vi.hoisted(() => ({ activeRoleName: "Doctor" }))
vi.mock("../assets/context/RoleContext.jsx", () => ({ useRole: () => role }))
vi.mock("../assets/context/LanguageContext.jsx", () => ({ useLanguage: () => ({ t: (s) => s, language: "en" }) }))
vi.mock("../services/api.js", () => ({
  default: {
    rxpad: {
      forVisit: vi.fn(), open: vi.fn(), get: vi.fn(), getPage: vi.fn(), savePage: vi.fn(), addPage: vi.fn(),
      removePage: vi.fn(), finalize: vi.fn(), sign: vi.fn(), amend: vi.fn(), void: vi.fn(), history: vi.fn(), pdf: vi.fn(),
    },
  },
}))

import api from "../services/api.js"
import PrescriptionPad from "../components/prescriptionPad/PrescriptionPad.jsx"

const paper = {
  hospital: { name: "Synthetic Hospital", lines: ["12 Test Road", "Testville, TS"] },
  doctor: { name: "Dr Synthetic", lines: ["MBBS, MD", "General Medicine", "Reg. No. MCI-1"] },
  patient: { name: "Pat Synthetic", uhid: "SPH-1", age: 41, gender: "Female" },
  visit: { id: 7, date: "2026-12-18T09:00:00Z" },
  vitals: "Vitals: BP 120/80 mmHg",
}
const page = (n, extra = {}) => ({ page_id: `00000000-0000-4000-8000-00000000000${n}`, page_number: n, revision: 0, stroke_count: 0, ...extra })
const rx = (extra = {}) => ({
  id: 3, status: "Draft", amends: null, is_editable: true, can: { write: true, void: true, amend: false },
  pages: [page(1)], paper, created_at: "2026-12-18T09:00:00Z", ...extra,
})
const emptyDoc = { schema: 1, width: 794, height: 1123, strokes: [] }

let host
let root
const flushAsync = () => act(async () => { await Promise.resolve(); await Promise.resolve() })
async function mount() {
  host = document.createElement("div")
  document.body.appendChild(host)
  root = createRoot(host)
  await act(async () => root.render(<PrescriptionPad visit={{ apiId: 7, patientApiId: 2 }} />))
  await flushAsync()
}
const button = (label) => Array.from(host.querySelectorAll("button")).find((b) => (b.textContent + (b.getAttribute("aria-label") || "")).includes(label))
const click = async (label) => { await act(async () => button(label).dispatchEvent(new MouseEvent("click", { bubbles: true }))); await flushAsync() }

beforeEach(() => {
  Object.values(api.rxpad).forEach((fn) => fn.mockReset())
  HTMLCanvasElement.prototype.getContext = vi.fn(() => new Proxy({}, { get: () => () => {}, set: () => true }))
  globalThis.ResizeObserver = class { constructor(cb) { this.cb = cb } observe() { this.cb([{ contentRect: { width: 500 } }]) } disconnect() {} }
  api.rxpad.getPage.mockResolvedValue({ ...page(1), document: emptyDoc })
  URL.createObjectURL = vi.fn(() => "blob:pdf")
  URL.revokeObjectURL = vi.fn()
})
afterEach(() => {
  act(() => root.unmount())
  host.remove()
})

describe("Digital Prescription Pad", () => {
  it("offers to open the pad when the visit has none, labelled as handwritten and not an order", async () => {
    api.rxpad.forVisit.mockResolvedValue({ results: [] })
    await mount()
    expect(host.textContent).toContain("Digital Prescription Pad")
    expect(host.textContent).toContain("not sent to the pharmacy or billing")
    api.rxpad.open.mockResolvedValue(rx())
    await click("Open prescription pad")
    expect(api.rxpad.open).toHaveBeenCalledWith(7)
    expect(host.querySelector('[data-testid="ink-surface"]')).not.toBeNull()
  })

  it("renders the paper from database details, with a floating toolbar and a draft mark", async () => {
    api.rxpad.forVisit.mockResolvedValue({ results: [{ id: 3, status: "Draft", created_at: "x" }] })
    api.rxpad.get.mockResolvedValue(rx())
    await mount()
    const text = host.querySelector('[data-testid="paper"]').textContent
    for (const needle of ["Synthetic Hospital", "Dr Synthetic", "MBBS, MD", "Reg. No. MCI-1", "Pat Synthetic", "SPH-1", "Visit ID: 7", "BP 120/80", "Page 1 of 1", "DRAFT", "Diagnosis", "Medicines", "Follow-up"]) {
      expect(text).toContain(needle)
    }
    expect(host.querySelector('[role="toolbar"]')).not.toBeNull()
  })

  it("fits the paper to a narrow container (responsive)", async () => {
    api.rxpad.forVisit.mockResolvedValue({ results: [{ id: 3, status: "Draft", created_at: "x" }] })
    api.rxpad.get.mockResolvedValue(rx())
    await mount()
    const paperEl = host.querySelector('[data-testid="paper"]')
    expect(paperEl.style.transform).toMatch(/scale\(0\.6/)
    expect(Math.round(parseFloat(paperEl.parentElement.style.width))).toBe(488)
  })

  it("adds a page and navigates between pages, keeping order", async () => {
    api.rxpad.forVisit.mockResolvedValue({ results: [{ id: 3, status: "Draft", created_at: "x" }] })
    api.rxpad.get.mockResolvedValue(rx())
    await mount()
    api.rxpad.addPage.mockResolvedValue(rx({ pages: [page(1), page(2)] }))
    api.rxpad.getPage.mockImplementation(async (_, id) => ({ ...(id.endsWith("2") ? page(2) : page(1)), document: emptyDoc }))
    await click("Add page")
    expect(host.textContent).toContain("Page 2 of 2")
    await click("Previous page")
    expect(host.textContent).toContain("Page 1 of 2")
    await click("Next page")
    expect(host.textContent).toContain("Page 2 of 2")
  })

  it("asks before deleting a page", async () => {
    api.rxpad.forVisit.mockResolvedValue({ results: [{ id: 3, status: "Draft", created_at: "x" }] })
    api.rxpad.get.mockResolvedValue(rx({ pages: [page(1), page(2)] }))
    await mount()
    await click("Delete page")
    expect(api.rxpad.removePage).not.toHaveBeenCalled()
    expect(document.body.textContent).toContain("Delete this page?")
    api.rxpad.removePage.mockResolvedValue(rx())
    await act(async () => Array.from(document.querySelectorAll("button")).find((b) => b.textContent === "Delete page" && b.closest('[role="dialog"], [role="alertdialog"]'))?.dispatchEvent(new MouseEvent("click", { bubbles: true })))
    await flushAsync()
    expect(api.rxpad.removePage).toHaveBeenCalledWith(3, page(1).page_id.slice(0, -1) + "1")
  })

  it("previews the PDF through the authenticated API", async () => {
    api.rxpad.forVisit.mockResolvedValue({ results: [{ id: 3, status: "Draft", created_at: "x" }] })
    api.rxpad.get.mockResolvedValue(rx())
    api.rxpad.pdf.mockResolvedValue(new Blob(["%PDF"], { type: "application/pdf" }))
    await mount()
    await click("Preview PDF")
    expect(api.rxpad.pdf).toHaveBeenCalledWith(3, { inline: true })
    expect(document.querySelector('iframe[title="Prescription PDF preview"]').getAttribute("src")).toBe("blob:pdf")
  })

  it("a finalized prescription is read-only with amend, and no toolbar or finalize", async () => {
    api.rxpad.forVisit.mockResolvedValue({ results: [{ id: 3, status: "Finalized", created_at: "x" }] })
    api.rxpad.get.mockResolvedValue(rx({ status: "Finalized", is_editable: false, can: { write: true, void: true, amend: true } }))
    await mount()
    expect(host.querySelector('[role="toolbar"]')).toBeNull()
    expect(button("Finalize")).toBeUndefined()
    expect(button("Amend")).toBeDefined()
    expect(button("Sign")).toBeDefined()
    expect(host.querySelector('[data-testid="ink-surface"]').style.touchAction).toBe("auto")
    expect(host.textContent).not.toContain("DRAFT")
  })

  it("only a doctor is offered the button to open a pad", async () => {
    role.activeRoleName = "Admin"
    api.rxpad.forVisit.mockResolvedValue({ results: [] })
    await mount()
    expect(button("Open prescription pad")).toBeUndefined()
    expect(host.textContent).toContain("Only the visit's doctor can open the pad")
    role.activeRoleName = "Doctor"
  })
})
