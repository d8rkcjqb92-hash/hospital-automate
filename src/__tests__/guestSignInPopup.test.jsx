import React, { act } from "react"
import { createRoot } from "react-dom/client"
import { MemoryRouter, Route, Routes, useLocation } from "react-router-dom"
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest"
import { SignInDialog } from "../components/auth/SignInDialog.jsx"
import GuestHome from "../pages/GuestHome.jsx"

globalThis.IS_REACT_ACT_ENVIRONMENT = true

const POPUP_DELAY_MS = 2500
const HOME = { pathname: "/" }

let host
let root

// Mirrors App's RoutesWithSignInDialog; the real forms need every auth provider.
function Harness() {
  const location = useLocation()
  const background = location.state?.backgroundLocation
  return (
    <>
      <output data-testid="path">{location.pathname + location.search}</output>
      <Routes location={background || location}>
        <Route path="/" element={<GuestHome />} />
      </Routes>
      {background && (
        <Routes>
          <Route path="/staff-login" element={<SignInDialog title="Staff sign in"><input /></SignInDialog>} />
          <Route path="/patient-login" element={<SignInDialog title="Sign in"><input /></SignInDialog>} />
        </Routes>
      )}
    </>
  )
}

const unmount = () => {
  act(() => root.unmount())
  host.remove()
}

function render(entry = "/") {
  host = document.createElement("div")
  document.body.appendChild(host)
  root = createRoot(host)
  act(() => root.render(<MemoryRouter initialEntries={[entry]}><Harness /></MemoryRouter>))
}

const path = () => host.querySelector("[data-testid='path']").textContent
const wait = (ms) => act(() => vi.advanceTimersByTime(ms))
const click = (label) => {
  const target = [...document.body.querySelectorAll("a, button")].find((el) => el.textContent.includes(label))
  act(() => target.click())
}

describe("guest home sign-in popup", () => {
  beforeEach(() => {
    vi.useFakeTimers()
    window.sessionStorage.clear()
  })

  afterEach(() => {
    unmount()
    vi.useRealTimers()
  })

  it("opens sign-in over the home page after the delay", () => {
    render()
    wait(POPUP_DELAY_MS - 1)
    expect(path()).toBe("/")
    wait(1)
    expect(path()).toBe("/patient-login")
    expect(host.textContent).toContain("Your care, organised in one place")
  })

  it("does not replace the booking sign-in the visitor opened first", () => {
    render()
    click("Book appointment")
    wait(POPUP_DELAY_MS)
    expect(path()).toBe("/patient-login?next=book")
  })

  it("does not replace the staff sign-in a protected page redirected to", () => {
    render({ pathname: "/staff-login", state: { from: { pathname: "/patients" }, backgroundLocation: HOME } })
    wait(POPUP_DELAY_MS)
    expect(path()).toBe("/staff-login")
  })

  it("does not cover a department message the visitor is reading", () => {
    render()
    click("Pharmacy")
    wait(POPUP_DELAY_MS)
    expect(path()).toBe("/")
  })

  it("opens only once per visit", () => {
    render()
    wait(POPUP_DELAY_MS)
    unmount()
    render()
    wait(POPUP_DELAY_MS)
    expect(path()).toBe("/")
  })
})
