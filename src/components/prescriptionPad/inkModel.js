// Pure ink model of the digital prescription pad: strokes, history and the
// eraser. Nothing here touches the DOM, so it is the same on every device and
// easy to test. The stroke format is the server's (backend/rxpad/strokes.py):
//   {id, tool, color, width, opacity, pts: [x0, y0, p0, x1, y1, p1, ...]}
// in page units (1 unit = 1 CSS px of an A4 page, 794 x 1123).

export const PAGE_WIDTH = 794
export const PAGE_HEIGHT = 1123
export const MAX_HISTORY = 100
export const DEFAULT_PRESSURE = 0.5

export const DRAWING_TOOLS = ["pen", "pencil", "highlighter"]
export const PALETTE = [
  { name: "Black", value: "#111827" },
  { name: "Blue", value: "#1d3fae" },
  { name: "Red", value: "#c62828" },
  { name: "Green", value: "#1b7f4b" },
]
export const HIGHLIGHT_COLORS = [
  { name: "Yellow", value: "#ffe14d" },
  { name: "Green", value: "#7ee08a" },
  { name: "Pink", value: "#ff9ec7" },
]
export const TOOL_DEFAULTS = {
  pen: { width: 2, opacity: 1, color: "#1d3fae" },
  pencil: { width: 2.4, opacity: 0.8, color: "#111827" },
  highlighter: { width: 14, opacity: 0.35, color: "#ffe14d" },
}
export const WIDTH_RANGE = { pen: [1, 8], pencil: [1, 8], highlighter: [8, 28], eraser: [10, 40] }

export const emptyDocument = () => ({ schema: 1, width: PAGE_WIDTH, height: PAGE_HEIGHT, strokes: [] })

// The width at one point: the same rule the server's PDF uses (strokes.py).
export function effectiveWidth(width, pressure, tool) {
  return tool === "highlighter" ? width : width * (0.5 + pressure)
}

const round = (value, places) => {
  const factor = 10 ** places
  return Math.round(value * factor) / factor
}

let counter = 0
export function newStrokeId() {
  counter += 1
  const random = Math.random().toString(36).slice(2, 8)
  return `s${Date.now().toString(36)}${counter.toString(36)}${random}`
}

export function makeStroke({ tool, color, width, opacity, points, id = newStrokeId() }) {
  const pts = []
  for (const point of points) {
    pts.push(round(point.x, 2), round(point.y, 2), round(point.p ?? DEFAULT_PRESSURE, 3))
  }
  return { id, tool, color, width: round(width, 2), opacity: round(opacity, 2), pts }
}

export function clampToPage(x, y) {
  return { x: Math.min(PAGE_WIDTH, Math.max(0, x)), y: Math.min(PAGE_HEIGHT, Math.max(0, y)) }
}

// --- undo / redo over immutable snapshots -----------------------------------

export function createHistory(strokes = []) {
  return { strokes, past: [], future: [] }
}

export function commit(history, strokes) {
  if (strokes === history.strokes) return history
  return { strokes, past: [...history.past, history.strokes].slice(-MAX_HISTORY), future: [] }
}

export const addStroke = (history, stroke) => commit(history, [...history.strokes, stroke])

export function removeStrokes(history, ids) {
  const drop = new Set(ids)
  const kept = history.strokes.filter((stroke) => !drop.has(stroke.id))
  return kept.length === history.strokes.length ? history : commit(history, kept)
}

export const clearPage = (history) => (history.strokes.length ? commit(history, []) : history)

export function undo(history) {
  if (!history.past.length) return history
  const past = history.past.slice(0, -1)
  return { strokes: history.past[history.past.length - 1], past, future: [history.strokes, ...history.future] }
}

export function redo(history) {
  if (!history.future.length) return history
  const [next, ...future] = history.future
  return { strokes: next, past: [...history.past, history.strokes], future }
}

export const canUndo = (history) => history.past.length > 0
export const canRedo = (history) => history.future.length > 0

// --- eraser --------------------------------------------------------------------

function distanceToSegment(px, py, ax, ay, bx, by) {
  const dx = bx - ax
  const dy = by - ay
  const lengthSquared = dx * dx + dy * dy
  const t = lengthSquared === 0 ? 0 : Math.max(0, Math.min(1, ((px - ax) * dx + (py - ay) * dy) / lengthSquared))
  return Math.hypot(px - (ax + t * dx), py - (ay + t * dy))
}

// Ids of the strokes the eraser at (x, y) touches: any point or segment within `radius`.
export function strokesHitBy(strokes, x, y, radius) {
  const hit = []
  for (const stroke of strokes) {
    const reach = radius + stroke.width / 2
    const pts = stroke.pts
    let touched = pts.length === 3 && Math.hypot(x - pts[0], y - pts[1]) <= reach
    for (let i = 3; !touched && i < pts.length; i += 3) {
      touched = distanceToSegment(x, y, pts[i - 3], pts[i - 2], pts[i], pts[i + 1]) <= reach
    }
    if (touched) hit.push(stroke.id)
  }
  return hit
}

// --- drawing to a canvas context -----------------------------------------------

// Draws one stroke at `scale` canvas pixels per page unit. Pen strokes vary in
// width with pressure; pencil and highlighter keep one width so translucent
// overlaps inside a stroke do not show.
export function drawStroke(ctx, stroke, scale = 1) {
  const { pts, tool } = stroke
  const count = pts.length / 3
  if (!count) return
  ctx.save()
  ctx.strokeStyle = stroke.color
  ctx.fillStyle = stroke.color
  ctx.globalAlpha = stroke.opacity
  ctx.lineCap = tool === "highlighter" ? "butt" : "round"
  ctx.lineJoin = "round"
  const px = (i) => pts[i * 3] * scale
  const py = (i) => pts[i * 3 + 1] * scale
  const widthAt = (i) => Math.max(0.4, effectiveWidth(stroke.width, pts[i * 3 + 2], tool) * scale)
  if (count === 1) {
    ctx.beginPath()
    ctx.arc(px(0), py(0), widthAt(0) / 2, 0, Math.PI * 2)
    ctx.fill()
  } else if (tool === "pen") {
    for (let i = 1; i < count; i += 1) {
      const startX = i === 1 ? px(0) : (px(i - 1) + px(i)) / 2
      const startY = i === 1 ? py(0) : (py(i - 1) + py(i)) / 2
      const endX = i === count - 1 ? px(i) : (px(i) + px(i + 1)) / 2
      const endY = i === count - 1 ? py(i) : (py(i) + py(i + 1)) / 2
      ctx.beginPath()
      ctx.moveTo(startX, startY)
      ctx.quadraticCurveTo(px(i), py(i), endX, endY)
      ctx.lineWidth = widthAt(i)
      ctx.stroke()
    }
  } else {
    let total = 0
    for (let i = 0; i < count; i += 1) total += pts[i * 3 + 2]
    ctx.lineWidth = Math.max(0.4, effectiveWidth(stroke.width, total / count, tool) * scale)
    ctx.beginPath()
    ctx.moveTo(px(0), py(0))
    for (let i = 1; i < count - 1; i += 1) ctx.quadraticCurveTo(px(i), py(i), (px(i) + px(i + 1)) / 2, (py(i) + py(i + 1)) / 2)
    ctx.lineTo(px(count - 1), py(count - 1))
    ctx.stroke()
  }
  ctx.restore()
}
