import React, { act, createContext, useContext } from "react"
import { createRoot } from "react-dom/client"
import { MemoryRouter } from "react-router-dom"
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest"

// D-07: text typed while a department was being saved was thrown away when the
// save finished. The form must not accept input while it is saving.
const mocks = vi.hoisted(() => ({ create: null, Selection: null, hospital: { id: 7, name: "Synthetic Hospital" } }))

vi.mock("../assets/context/PatientContext.jsx", () => ({
  usePatient: () => ({ selectedHospital: mocks.hospital }),
}))
vi.mock("../services/api.js", () => ({
  default: {
    departments: { list: vi.fn().mockResolvedValue([]), create: (...args) => mocks.create(...args), update: vi.fn() },
    doctors: { list: vi.fn().mockResolvedValue([]) },
  },
}))

import { LanguageProvider } from "../assets/context/LanguageProvider.jsx"
import Departments from "../pages/admin/Departments.jsx"

globalThis.IS_REACT_ACT_ENVIRONMENT = true
mocks.Selection = createContext(null)

let host
let root
const flush = () => act(() => new Promise((resolve) => setTimeout(resolve, 0)))

function type(element, value) {
  act(() => {
    Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, "value").set.call(element, value)
    element.dispatchEvent(new Event("input", { bubbles: true }))
  })
}

beforeEach(() => {
  host = document.createElement("div")
  document.body.appendChild(host)
  root = createRoot(host)
})
afterEach(() => {
  act(() => root.unmount())
  host.remove()
  vi.restoreAllMocks()
})

async function openForm() {
  await act(async () => {
    root.render(<LanguageProvider><MemoryRouter><Departments /></MemoryRouter></LanguageProvider>)
  })
  await flush()
  const add = [...document.body.querySelectorAll("button")].find((b) => /add department/i.test(b.textContent))
  act(() => add.click())
}

describe("Departments form while saving", () => {
  it("locks every field until the save has finished", async () => {
    let finish
    mocks.create = vi.fn(() => new Promise((resolve) => { finish = resolve }))
    await openForm()
    type(document.body.querySelector("form input[name='name']"), "Cardiology")

    await act(async () => document.body.querySelector("form").dispatchEvent(new Event("submit", { bubbles: true, cancelable: true })))

    const fields = [...document.body.querySelectorAll("form input, form select, form textarea")]
    expect(fields.length).toBeGreaterThan(0)
    expect(fields.every((field) => field.closest("fieldset")?.disabled || field.disabled)).toBe(true)

    await act(async () => finish({ id: 1 }))
    await flush()
  })

  it("lets the user type again once the save has failed, with the text kept", async () => {
    mocks.create = vi.fn().mockRejectedValue(new Error("Code already used"))
    await openForm()
    type(document.body.querySelector("form input[name='name']"), "Cardiology")

    await act(async () => document.body.querySelector("form").dispatchEvent(new Event("submit", { bubbles: true, cancelable: true })))
    await flush()

    const name = document.body.querySelector("form input[name='name']")
    expect(name.closest("fieldset")?.disabled).toBeFalsy()
    expect(name.value).toBe("Cardiology")
    expect(document.body.textContent).toContain("Code already used")
  })
})
