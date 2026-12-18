import { Eraser, Highlighter, Hand, Minus, Pencil, PenLine, Plus, Redo2, ScanLine, Trash2, Undo2, Type } from "lucide-react"
import { HIGHLIGHT_COLORS, PALETTE, WIDTH_RANGE } from "./inkModel.js"

// A compact floating toolbar: it overlays the top of the writing area as a
// small pill so the page keeps all its space.

function IconButton({ icon: Icon, label, active = false, disabled = false, onClick }) {
  return (
    <button
      type="button"
      aria-label={label}
      title={label}
      aria-pressed={active || undefined}
      disabled={disabled}
      onClick={onClick}
      className={`inline-flex h-9 w-9 items-center justify-center rounded-lg transition-colors disabled:opacity-35 ${
        active ? "bg-teal-500 text-white shadow" : "text-white/85 hover:bg-white/10"
      }`}
    >
      <Icon size={18} aria-hidden="true" />
    </button>
  )
}

const Divider = () => <span aria-hidden="true" className="mx-1 h-6 w-px bg-white/20" />

export default function PadToolbar({
  tool, color, width, onTool, onColor, onWidth, canUndo, canRedo, onUndo, onRedo, onClear,
  zoom, onZoom, showGuides, onGuides, allowFinger, onAllowFinger, disabled,
}) {
  const colors = tool === "highlighter" ? HIGHLIGHT_COLORS : PALETTE
  const [min, max] = WIDTH_RANGE[tool]
  return (
    <div
      role="toolbar"
      aria-label="Drawing tools"
      className="sticky bottom-3 z-20 mx-auto mt-3 flex w-fit max-w-full flex-wrap items-center justify-center gap-0.5 rounded-2xl border border-white/15 bg-[#0b3d3b]/95 px-2 py-1 text-white shadow-xl backdrop-blur"
    >
      <IconButton icon={PenLine} label="Pen" active={tool === "pen"} disabled={disabled} onClick={() => onTool("pen")} />
      <IconButton icon={Pencil} label="Pencil" active={tool === "pencil"} disabled={disabled} onClick={() => onTool("pencil")} />
      <IconButton icon={Highlighter} label="Highlighter" active={tool === "highlighter"} disabled={disabled} onClick={() => onTool("highlighter")} />
      <IconButton icon={Eraser} label="Eraser" active={tool === "eraser"} disabled={disabled} onClick={() => onTool("eraser")} />
      <Divider />
      {tool !== "eraser" && (
        <div role="group" aria-label="Ink colour" className="flex items-center gap-1 px-1">
          {colors.map((entry) => (
            <button
              key={entry.value}
              type="button"
              aria-label={`${entry.name} ink`}
              aria-pressed={color === entry.value}
              disabled={disabled}
              onClick={() => onColor(entry.value)}
              className={`h-6 w-6 rounded-full border-2 ${color === entry.value ? "border-white ring-2 ring-teal-300" : "border-transparent ring-1 ring-white/40"}`}
              style={{ background: entry.value }}
            />
          ))}
        </div>
      )}
      <label className="flex items-center gap-1 px-1 text-[12px] text-white/80">
        <span className="sr-only">{tool === "eraser" ? "Eraser size" : "Line thickness"}</span>
        <input
          type="range" min={min} max={max} step="0.5" value={Math.min(max, Math.max(min, width))}
          disabled={disabled} onChange={(event) => onWidth(Number(event.target.value))} className="w-20 accent-teal-300"
        />
      </label>
      <Divider />
      <IconButton icon={Undo2} label="Undo" disabled={disabled || !canUndo} onClick={onUndo} />
      <IconButton icon={Redo2} label="Redo" disabled={disabled || !canRedo} onClick={onRedo} />
      <IconButton icon={Trash2} label="Clear page" disabled={disabled} onClick={onClear} />
      <Divider />
      <IconButton icon={Minus} label="Zoom out" disabled={zoom <= 0.5} onClick={() => onZoom(zoom - 0.1)} />
      <span className="w-10 text-center text-[12px] tabular-nums text-white/80" aria-live="polite">{Math.round(zoom * 100)}%</span>
      <IconButton icon={Plus} label="Zoom in" disabled={zoom >= 2.5} onClick={() => onZoom(zoom + 0.1)} />
      <Divider />
      <IconButton icon={Type} label="Guide labels" active={showGuides} onClick={onGuides} />
      <IconButton icon={allowFinger ? Hand : ScanLine} label={allowFinger ? "Finger writing on (stylus and touch)" : "Stylus-only mode (finger scrolls)"} active={allowFinger} disabled={disabled} onClick={onAllowFinger} />
    </div>
  )
}
