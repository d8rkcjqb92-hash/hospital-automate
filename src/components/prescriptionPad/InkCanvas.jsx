import { useEffect, useRef, useState } from "react"
import { PAGE_HEIGHT, PAGE_WIDTH, clampToPage, DEFAULT_PRESSURE, drawStroke, makeStroke, strokesHitBy } from "./inkModel.js"

// Real vector ink on two stacked canvases: the lower one repaints committed
// strokes, the upper one shows the stroke being written (low latency). Input
// is Pointer Events only, so mouse, touch and stylus (Apple Pencil on iPad,
// Android stylus) share one path. Pressure comes from `pointerType === "pen"`.

const PALM_WINDOW_MS = 800 // touches this soon after a pen event are a resting palm
const PALM_CONTACT_PX = 40 // a touch this wide is a palm, not a fingertip
const MIN_STEP = 0.35 // page units: ignore jitter below this
const ERASER_RADIUS = 10

function useCanvasRatio(zoom) {
  const dpr = typeof window === "undefined" ? 1 : window.devicePixelRatio || 1
  return Math.min(3, dpr * Math.max(1, zoom))
}

export default function InkCanvas({
  strokes, tool, color, width, opacity, readOnly = false, allowFinger = false, zoom = 1,
  eraserRadius = ERASER_RADIUS, onStroke, onErase,
}) {
  const baseRef = useRef(null)
  const liveRef = useRef(null)
  const session = useRef(null)
  const lastPenAt = useRef(0)
  const frame = useRef(0)
  const [hidden, setHidden] = useState(null)
  const ratio = useCanvasRatio(zoom)
  const canvasW = Math.round(PAGE_WIDTH * ratio)
  const canvasH = Math.round(PAGE_HEIGHT * ratio)

  // Committed ink: repaint whenever strokes, resolution or the erase preview change.
  useEffect(() => {
    const ctx = baseRef.current?.getContext("2d")
    if (!ctx) return
    ctx.clearRect(0, 0, canvasW, canvasH)
    for (const stroke of strokes) {
      if (!hidden || !hidden.has(stroke.id)) drawStroke(ctx, stroke, ratio)
    }
  }, [strokes, hidden, ratio, canvasW, canvasH])

  // A stylus must never scroll the page while it writes: iPadOS delivers
  // stylus touches as touch events, which only a non-passive listener can cancel.
  useEffect(() => {
    const element = liveRef.current
    if (!element || readOnly) return undefined
    const block = (event) => {
      const stylus = Array.from(event.changedTouches || []).some((touch) => touch.touchType === "stylus")
      if (stylus || (session.current && session.current.pointerType !== "touch")) event.preventDefault()
    }
    element.addEventListener("touchstart", block, { passive: false })
    element.addEventListener("touchmove", block, { passive: false })
    return () => {
      element.removeEventListener("touchstart", block)
      element.removeEventListener("touchmove", block)
    }
  }, [readOnly])

  useEffect(() => () => cancelAnimationFrame(frame.current), [])

  const toPage = (event) => {
    const rect = liveRef.current.getBoundingClientRect()
    const x = ((event.clientX - rect.left) * PAGE_WIDTH) / (rect.width || PAGE_WIDTH)
    const y = ((event.clientY - rect.top) * PAGE_HEIGHT) / (rect.height || PAGE_HEIGHT)
    const point = clampToPage(x, y)
    const pressure = event.pointerType === "pen" && event.pressure > 0 ? event.pressure : DEFAULT_PRESSURE
    return { ...point, p: pressure }
  }

  const paintLive = () => {
    frame.current = 0
    const ctx = liveRef.current?.getContext("2d")
    const current = session.current
    if (!ctx || !current || current.erasing) return
    ctx.clearRect(0, 0, canvasW, canvasH)
    drawStroke(ctx, makeStroke({ tool, color, width, opacity, points: current.points, id: "live" }), ratio)
  }

  const eraseAt = (point) => {
    const current = session.current
    const found = strokesHitBy(strokes, point.x, point.y, eraserRadius).filter((id) => !current.hit.has(id))
    if (!found.length) return
    found.forEach((id) => current.hit.add(id))
    setHidden(new Set(current.hit))
  }

  const accepts = (event) => {
    if (readOnly || session.current) return false
    if (event.pointerType === "mouse") return event.button === 0
    if (event.pointerType === "touch") {
      if (!allowFinger) return false
      if (Date.now() - lastPenAt.current < PALM_WINDOW_MS) return false
      return Math.max(event.width || 0, event.height || 0) <= PALM_CONTACT_PX
    }
    return true // pen
  }

  const onPointerDown = (event) => {
    if (event.pointerType === "pen") lastPenAt.current = Date.now()
    if (!accepts(event)) return
    event.preventDefault()
    event.currentTarget.setPointerCapture?.(event.pointerId)
    const penEraser = event.pointerType === "pen" && (event.buttons & 32) !== 0
    const erasing = tool === "eraser" || penEraser
    const point = toPage(event)
    session.current = { pointerId: event.pointerId, pointerType: event.pointerType, erasing, points: [point], hit: new Set() }
    if (erasing) eraseAt(point)
    else if (!frame.current) frame.current = requestAnimationFrame(paintLive)
  }

  const onPointerMove = (event) => {
    if (event.pointerType === "pen") lastPenAt.current = Date.now()
    const current = session.current
    if (!current || current.pointerId !== event.pointerId) return
    event.preventDefault()
    const samples = event.nativeEvent?.getCoalescedEvents?.() || []
    for (const sample of samples.length ? samples : [event]) {
      const point = toPage(sample)
      const last = current.points[current.points.length - 1]
      if (Math.hypot(point.x - last.x, point.y - last.y) < MIN_STEP && !current.erasing) continue
      current.points.push(point)
      if (current.erasing) eraseAt(point)
    }
    if (!current.erasing && !frame.current) frame.current = requestAnimationFrame(paintLive)
  }

  const finish = (event, cancelled) => {
    const current = session.current
    if (!current || current.pointerId !== event.pointerId) return
    session.current = null
    cancelAnimationFrame(frame.current)
    frame.current = 0
    liveRef.current?.getContext("2d")?.clearRect(0, 0, canvasW, canvasH)
    event.currentTarget.releasePointerCapture?.(event.pointerId)
    if (current.erasing) {
      setHidden(null)
      if (current.hit.size) onErase?.([...current.hit])
      return
    }
    // A cancelled touch is a gesture (scroll/zoom) taking over, not writing.
    if (cancelled && current.pointerType === "touch") return
    onStroke?.(makeStroke({ tool, color, width, opacity, points: current.points }))
  }

  const touchAction = readOnly ? "auto" : allowFinger ? "none" : "pan-x pan-y pinch-zoom"
  const cursor = readOnly ? "default" : tool === "eraser" ? "cell" : "crosshair"

  return (
    <>
      <canvas ref={baseRef} width={canvasW} height={canvasH} aria-hidden="true" data-testid="ink-base"
        className="pointer-events-none absolute inset-0 h-full w-full" />
      <canvas
        ref={liveRef}
        width={canvasW}
        height={canvasH}
        role="img"
        aria-label={readOnly ? "Handwritten prescription page (read only)" : "Writing area: draw with a stylus, mouse or touch"}
        data-testid="ink-surface"
        className="absolute inset-0 h-full w-full select-none"
        style={{ touchAction, cursor, WebkitTouchCallout: "none", WebkitUserSelect: "none" }}
        onPointerDown={onPointerDown}
        onPointerMove={onPointerMove}
        onPointerUp={(event) => finish(event, false)}
        onPointerCancel={(event) => finish(event, true)}
        onContextMenu={(event) => event.preventDefault()}
      />
    </>
  )
}
