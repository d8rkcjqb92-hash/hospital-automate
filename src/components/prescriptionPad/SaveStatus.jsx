import { CloudOff, LoaderCircle, Check, TriangleAlert, PencilLine } from "lucide-react"
import { SAVE_STATE } from "./usePageAutosave.js"

const LOOK = {
  [SAVE_STATE.SAVED]: { icon: Check, tone: "text-emerald-700 bg-emerald-50", text: "Saved" },
  [SAVE_STATE.SAVING]: { icon: LoaderCircle, tone: "text-ink-700 bg-ink-100", text: "Saving…", spin: true },
  [SAVE_STATE.UNSAVED]: { icon: PencilLine, tone: "text-amber-800 bg-amber-50", text: "Unsaved changes" },
  [SAVE_STATE.OFFLINE]: { icon: CloudOff, tone: "text-amber-800 bg-amber-50", text: "Offline – changes stored locally" },
  [SAVE_STATE.FAILED]: { icon: TriangleAlert, tone: "text-red-700 bg-red-50", text: "Save failed" },
  [SAVE_STATE.CONFLICT]: { icon: TriangleAlert, tone: "text-red-700 bg-red-50", text: "Changed elsewhere" },
}

// "Saved" is shown only after the server confirmed the write (usePageAutosave).
export default function SaveStatus({ state, lastSavedAt, onRetry }) {
  const look = LOOK[state]
  const Icon = look.icon
  return (
    <span role="status" aria-live="polite" data-state={state} className={`inline-flex items-center gap-1.5 rounded-full px-2.5 py-1 text-[12.5px] font-medium ${look.tone}`}>
      <Icon size={14} aria-hidden="true" className={look.spin ? "animate-spin" : ""} />
      {look.text}
      {state === SAVE_STATE.SAVED && lastSavedAt && (
        <span className="font-normal text-ink-500">{lastSavedAt.toLocaleTimeString([], { hour: "2-digit", minute: "2-digit" })}</span>
      )}
      {(state === SAVE_STATE.FAILED || state === SAVE_STATE.OFFLINE) && (
        <button type="button" onClick={onRetry} className="ml-1 font-semibold underline">Retry</button>
      )}
    </span>
  )
}
