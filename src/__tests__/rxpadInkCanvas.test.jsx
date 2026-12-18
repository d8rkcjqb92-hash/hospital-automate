import React, { act } from "react"
import { createRoot } from "react-dom/client"
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest"
import InkCanvas from "../components/prescriptionPad/InkCanvas.jsx"
import { makeStroke } from "../components/prescriptionPad/inkModel.js"

globalThis.IS_REACT_ACT_ENVIRONMENT = true

const drawn = []
beforeEach(() => {
  drawn.length = 0
  HTMLCanvasElement.prototype.getContext = vi.fn(() => new Proxy({}, {
    get: (_, name) => (name === "canvas" ? null : (...args) => drawn.push([name, ...args])),
    set: () => true,
  }))
})

let host
let root
afterEach(() => {
  act(() => root?.unmount())
  host?.remove()
})

function mount(props = {}) {
  const onStroke = vi.fn()
  const onErase = vi.fn()
  host = document.createElement("div")
  document.body.appendChild(host)
  root = createRoot(host)
  act(() => {
    root.render(
      <InkCanvas strokes={[]} tool="pen" color="#1d3fae" width={2} opacity={1} onStroke={onStroke} onErase={onErase} {...props} />,
    )
  })
  return { surface: host.querySelector('[data-testid="ink-surface"]'), onStroke, onErase }
}

function pointer(target, type, init) {
  const event = new MouseEvent(type, { bubbles: true, cancelable: true, clientX: init.x, clientY: init.y, button: init.button ?? 0 })
  Object.defineProperties(event, {
    pointerId: { value: init.id ?? 1 }, pointerType: { value: init.kind }, pressure: { value: init.pressure ?? 0 },
    width: { value: init.width ?? 1 }, height: { value: init.height ?? 1 }, buttons: { value: init.buttons ?? 1 },
  })
  act(() => { target.dispatchEvent(event) })
}

const drag = (target, kind, path, extra = {}) => {
  path.forEach(([x, y], index) => pointer(target, index === 0 ? "pointerdown" : "pointermove", { x, y, kind, ...extra }))
  const [x, y] = path[path.length - 1]
  pointer(target, "pointerup", { x, y, kind, ...extra })
}

describe("InkCanvas input", () => {
  it("draws a stroke with the mouse and reports it in page units", () => {
    const { surface, onStroke } = mount()
    drag(surface, "mouse", [[100, 200], [120, 210], [140, 230]])
    expect(onStroke).toHaveBeenCalledTimes(1)
    const stroke = onStroke.mock.calls[0][0]
    expect(stroke.tool).toBe("pen")
    expect(stroke.color).toBe("#1d3fae")
    expect(stroke.pts.slice(0, 2)).toEqual([100, 200])
    expect(stroke.pts).toHaveLength(9)
    expect(stroke.pts[2]).toBe(0.5)
  })

  it("records stylus pressure", () => {
    const { surface, onStroke } = mount()
    pointer(surface, "pointerdown", { x: 10, y: 10, kind: "pen", pressure: 0.2 })
    pointer(surface, "pointermove", { x: 30, y: 12, kind: "pen", pressure: 0.9 })
    pointer(surface, "pointerup", { x: 30, y: 12, kind: "pen", pressure: 0 })
    expect(onStroke.mock.calls[0][0].pts.filter((_, i) => i % 3 === 2)).toEqual([0.2, 0.9])
  })

  it("ignores a finger by default (stylus-only) so it can scroll", () => {
    const { surface, onStroke } = mount()
    drag(surface, "touch", [[50, 50], [80, 80]])
    expect(onStroke).not.toHaveBeenCalled()
    expect(surface.style.touchAction).toBe("pan-x pan-y pinch-zoom")
  })

  it("writes with a finger when allowed, and then owns touch so the page does not scroll", () => {
    const { surface, onStroke } = mount({ allowFinger: true })
    drag(surface, "touch", [[50, 50], [80, 80]])
    expect(onStroke).toHaveBeenCalledTimes(1)
    expect(surface.style.touchAction).toBe("none")
  })

  it("rejects a resting palm: wide contact, or touch just after the pen", () => {
    const { surface, onStroke } = mount({ allowFinger: true })
    drag(surface, "touch", [[50, 50], [80, 80]], { width: 90, height: 90 })
    expect(onStroke).not.toHaveBeenCalled()
    pointer(surface, "pointermove", { x: 5, y: 5, kind: "pen", id: 9, buttons: 0 })
    drag(surface, "touch", [[50, 50], [80, 80]], { id: 2 })
    expect(onStroke).not.toHaveBeenCalled()
  })

  it("a second finger cannot start a stroke while one is in progress", () => {
    const { surface, onStroke } = mount({ allowFinger: true })
    pointer(surface, "pointerdown", { x: 10, y: 10, kind: "touch", id: 1 })
    pointer(surface, "pointerdown", { x: 300, y: 300, kind: "touch", id: 2 })
    pointer(surface, "pointerup", { x: 300, y: 300, kind: "touch", id: 2 })
    expect(onStroke).not.toHaveBeenCalled()
  })

  it("ignores the right mouse button", () => {
    const { surface, onStroke } = mount()
    drag(surface, "mouse", [[1, 1], [20, 20]], { button: 2 })
    expect(onStroke).not.toHaveBeenCalled()
  })

  it("erases whole strokes in one step", () => {
    const strokes = [makeStroke({ id: "a", tool: "pen", color: "#000000", width: 2, opacity: 1, points: [{ x: 100, y: 100 }, { x: 200, y: 100 }] })]
    const { surface, onErase, onStroke } = mount({ strokes, tool: "eraser" })
    drag(surface, "mouse", [[150, 102], [160, 104]])
    expect(onErase).toHaveBeenCalledWith(["a"])
    expect(onStroke).not.toHaveBeenCalled()
  })

  it("does nothing when read only", () => {
    const { surface, onStroke } = mount({ readOnly: true })
    drag(surface, "mouse", [[1, 1], [20, 20]])
    expect(onStroke).not.toHaveBeenCalled()
    expect(surface.style.touchAction).toBe("auto")
  })

  it("paints committed strokes onto the page canvas", () => {
    const strokes = [makeStroke({ id: "a", tool: "pen", color: "#000000", width: 2, opacity: 1, points: [{ x: 1, y: 1 }, { x: 9, y: 9 }, { x: 20, y: 5 }] })]
    mount({ strokes })
    expect(drawn.some(([name]) => name === "quadraticCurveTo")).toBe(true)
  })

  it("keeps the canvas at the A4 page size, sharper when zoomed", () => {
    const { surface } = mount({ zoom: 2 })
    expect(surface.width).toBeGreaterThanOrEqual(794 * 2)
    expect(surface.height / surface.width).toBeCloseTo(1123 / 794, 1)
  })
})
