import React, { act } from "react"
import { createRoot } from "react-dom/client"
import { MemoryRouter, Route, Routes } from "react-router-dom"
import { afterEach, beforeEach, describe, expect, it } from "vitest"

import { LanguageProvider } from "../assets/context/LanguageProvider.jsx"
import NotFound from "../pages/NotFound.jsx"

// D-06: an unknown address such as /bloodbank used to draw an empty page.
globalThis.IS_REACT_ACT_ENVIRONMENT = true

let host
let root

beforeEach(() => {
  host = document.createElement("div")
  document.body.appendChild(host)
  root = createRoot(host)
})

afterEach(() => {
  act(() => root.unmount())
  host.remove()
})

function renderAt(path) {
  act(() => root.render(
    <LanguageProvider>
      <MemoryRouter initialEntries={[path]}>
        <Routes>
          <Route path="/known" element={<p>Known page</p>} />
          <Route path="*" element={<NotFound />} />
        </Routes>
      </MemoryRouter>
    </LanguageProvider>,
  ))
}

describe("NotFound", () => {
  it("says the page does not exist instead of drawing nothing", () => {
    renderAt("/bloodbank")

    expect(host.textContent).toContain("Page not found")
    expect(host.querySelector("h1")).toBeTruthy()
  })

  it("offers a way back to the home page", () => {
    renderAt("/bloodbank")

    const link = [...host.querySelectorAll("a")].find((a) => a.getAttribute("href") === "/")
    expect(link).toBeTruthy()
  })

  it("does not replace a page that exists", () => {
    renderAt("/known")

    expect(host.textContent).toContain("Known page")
    expect(host.textContent).not.toContain("Page not found")
  })

  it("does not echo the address back into the page", () => {
    renderAt("/<img src=x onerror=alert(1)>")

    expect(host.querySelector("img")).toBeNull()
  })
})
