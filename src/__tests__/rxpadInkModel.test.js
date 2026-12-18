import { describe, expect, it } from "vitest"
import {
  PAGE_HEIGHT, PAGE_WIDTH, addStroke, canRedo, canUndo, clearPage, createHistory, effectiveWidth, makeStroke, redo,
  removeStrokes, strokesHitBy, undo,
} from "../components/prescriptionPad/inkModel.js"

const line = (id, x, y, extra = {}) =>
  makeStroke({ id, tool: "pen", color: "#111827", width: 2, opacity: 1, points: [{ x, y, p: 0.5 }, { x: x + 40, y, p: 0.5 }], ...extra })

describe("ink model", () => {
  it("builds a stroke in the server's flat x,y,pressure format", () => {
    const stroke = makeStroke({ id: "a", tool: "pen", color: "#112233", width: 2.004, opacity: 1, points: [{ x: 1.234, y: 2.345, p: 0.4 }, { x: 3, y: 4 }] })
    expect(stroke.pts).toEqual([1.23, 2.35, 0.4, 3, 4, 0.5])
    expect(stroke.width).toBe(2)
    expect(PAGE_WIDTH).toBe(794)
    expect(PAGE_HEIGHT).toBe(1123)
  })

  it("scales pen width with pressure and keeps the highlighter constant", () => {
    expect(effectiveWidth(2, 0.5, "pen")).toBe(2)
    expect(effectiveWidth(2, 1, "pen")).toBe(3)
    expect(effectiveWidth(2, 0, "pencil")).toBe(1)
    expect(effectiveWidth(14, 0.9, "highlighter")).toBe(14)
  })

  it("undoes and redoes, and a new action drops the redo branch", () => {
    let history = createHistory()
    history = addStroke(history, line("a", 10, 10))
    history = addStroke(history, line("b", 10, 30))
    expect(history.strokes.map((s) => s.id)).toEqual(["a", "b"])
    history = undo(history)
    expect(history.strokes.map((s) => s.id)).toEqual(["a"])
    expect(canRedo(history)).toBe(true)
    history = redo(history)
    expect(history.strokes).toHaveLength(2)
    history = undo(undo(history))
    expect(canUndo(history)).toBe(false)
    expect(undo(history)).toBe(history)
    history = addStroke(history, line("c", 10, 50))
    expect(canRedo(history)).toBe(false)
  })

  it("clearing a page can be undone", () => {
    let history = addStroke(createHistory(), line("a", 10, 10))
    history = clearPage(history)
    expect(history.strokes).toEqual([])
    expect(undo(history).strokes).toHaveLength(1)
    expect(clearPage(createHistory())).toEqual(createHistory())
  })

  it("keeps at most 100 undo steps", () => {
    let history = createHistory()
    for (let i = 0; i < 130; i += 1) history = addStroke(history, line(`s${i}`, 10, 10))
    expect(history.past).toHaveLength(100)
  })

  it("the eraser hits only strokes it touches, and removal is one undo step", () => {
    let history = createHistory([line("near", 100, 100), line("far", 100, 400)])
    expect(strokesHitBy(history.strokes, 120, 103, 8)).toEqual(["near"])
    expect(strokesHitBy(history.strokes, 600, 600, 8)).toEqual([])
    history = removeStrokes(history, ["near", "far"])
    expect(history.strokes).toEqual([])
    expect(undo(history).strokes).toHaveLength(2)
    expect(removeStrokes(history, ["missing"])).toBe(history)
  })

  it("a single dot can be erased", () => {
    const dot = makeStroke({ id: "dot", tool: "pen", color: "#000000", width: 3, opacity: 1, points: [{ x: 50, y: 50 }] })
    expect(strokesHitBy([dot], 53, 50, 5)).toEqual(["dot"])
  })
})
