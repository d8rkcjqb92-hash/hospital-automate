import { useCallback, useEffect, useRef, useState } from "react"
import api from "../../services/api.js"
import { Alert, Button, SkeletonRows, useConfirm } from "../ui"
import InkCanvas from "./InkCanvas.jsx"
import PadToolbar from "./PadToolbar.jsx"
import PaperPage from "./PaperPage.jsx"
import SaveStatus from "./SaveStatus.jsx"
import { SAVE_STATE, usePageAutosave } from "./usePageAutosave.js"
import {
  PAGE_HEIGHT, PAGE_WIDTH, TOOL_DEFAULTS, addStroke, canRedo, canUndo, clearPage, createHistory, redo,
  removeStrokes, undo,
} from "./inkModel.js"

const SETTINGS_KEY = "hms.rxpad.settings"
const MIN_ZOOM = 0.5
const MAX_ZOOM = 2.5

function loadSettings() {
  try {
    return JSON.parse(localStorage.getItem(SETTINGS_KEY) || "{}")
  } catch {
    return {}
  }
}

const toDocument = (strokes) => ({ schema: 1, width: PAGE_WIDTH, height: PAGE_HEIGHT, strokes })

// Loads one page's ink, then hands it to the surface. Keyed by page id by the
// parent, so a different page is a fresh editor with its own autosave.
export default function PageEditor({ prescription, page, editable, registerFlush, pageCount }) {
  const [loaded, setLoaded] = useState(null)
  const [error, setError] = useState("")
  const [attempt, setAttempt] = useState(0)

  useEffect(() => {
    let cancelled = false
    setError("")
    api.rxpad.getPage(prescription.id, page.page_id)
      .then((data) => !cancelled && setLoaded(data))
      .catch((failure) => !cancelled && setError(failure.message || "Could not load this page."))
    return () => {
      cancelled = true
    }
  }, [prescription.id, page.page_id, attempt])

  if (error) {
    return <Alert tone="danger" action={<Button size="sm" variant="secondary" onClick={() => setAttempt((n) => n + 1)}>Retry</Button>}>{error}</Alert>
  }
  if (!loaded) return <SkeletonRows rows={4} />
  return (
    <PageSurface prescription={prescription} page={page} editable={editable} pageCount={pageCount}
      initial={loaded} registerFlush={registerFlush} />
  )
}

function PageSurface({ prescription, page, editable, pageCount, initial, registerFlush }) {
  const settings = useRef(loadSettings()).current
  const [confirm, confirmDialog] = useConfirm()
  const [tool, setTool] = useState(settings.tool || "pen")
  const [look, setLook] = useState({ ...TOOL_DEFAULTS, ...(settings.look || {}) })
  const [allowFinger, setAllowFinger] = useState(Boolean(settings.allowFinger))
  const [showGuides, setShowGuides] = useState(settings.showGuides !== false)
  const [zoom, setZoom] = useState(null)
  const [fitZoom, setFitZoom] = useState(1)
  const [recovered, setRecovered] = useState(false)
  const wrapRef = useRef(null)
  const historyRef = useRef(createHistory(initial.document.strokes))
  const [history, setHistory] = useState(historyRef.current)
  const autosave = usePageAutosave({
    prescriptionId: prescription.id, pageId: page.page_id, revision: initial.revision, enabled: editable,
  })
  const { markDirty, flush, recover, conflict, overwriteWith, adoptServerVersion } = autosave

  const apply = useCallback((change) => {
    const next = change(historyRef.current)
    if (next === historyRef.current) return
    historyRef.current = next
    setHistory(next)
    markDirty(toDocument(next.strokes))
  }, [markDirty])

  // Handwriting a refresh or crash left unsaved on this device.
  useEffect(() => {
    if (!editable) return
    let cancelled = false
    recover().then((found) => {
      if (cancelled || !found) return
      if (JSON.stringify(found.document.strokes) === JSON.stringify(historyRef.current.strokes)) return
      historyRef.current = createHistory(found.document.strokes)
      setHistory(historyRef.current)
      markDirty(found.document)
      setRecovered(true)
    })
    return () => {
      cancelled = true
    }
  }, [editable, recover, markDirty])

  useEffect(() => {
    registerFlush?.(flush)
    return () => registerFlush?.(null)
  }, [flush, registerFlush])

  useEffect(() => {
    try {
      localStorage.setItem(SETTINGS_KEY, JSON.stringify({ tool, look, allowFinger, showGuides }))
    } catch {
      // Settings simply do not persist.
    }
  }, [tool, look, allowFinger, showGuides])

  // Fit the page to the available width until the doctor zooms by hand.
  useEffect(() => {
    const element = wrapRef.current
    if (!element || typeof ResizeObserver === "undefined") return undefined
    const observer = new ResizeObserver(([entry]) => {
      setFitZoom(Math.min(1.3, Math.max(0.35, (entry.contentRect.width - 12) / PAGE_WIDTH)))
    })
    observer.observe(element)
    return () => observer.disconnect()
  }, [])

  // The browser warns before leaving with ink the server has not confirmed.
  useEffect(() => {
    if (autosave.state === SAVE_STATE.SAVED || !editable) return undefined
    const warn = (event) => event.preventDefault()
    window.addEventListener("beforeunload", warn)
    return () => window.removeEventListener("beforeunload", warn)
  }, [autosave.state, editable])

  const current = tool === "eraser" ? look.pen : look[tool]
  const effectiveZoom = zoom ?? fitZoom
  const setOne = (patch) => setLook((all) => ({ ...all, ...(tool === "eraser" ? {} : { [tool]: { ...all[tool], ...patch } }) }))
  const [eraserSize, setEraserSize] = useState(14)

  const onClear = async () => {
    if (!history.strokes.length) return
    const ok = await confirm({ title: "Clear this page?", message: "All handwriting on this page will be removed. You can undo it straight after.", confirmLabel: "Clear page", destructive: true })
    if (ok) apply(clearPage)
  }

  const onKeyDown = (event) => {
    if (!(event.metaKey || event.ctrlKey) || event.key.toLowerCase() !== "z") return
    event.preventDefault()
    apply(event.shiftKey ? redo : undo)
  }

  return (
    <div ref={wrapRef} onKeyDown={onKeyDown} tabIndex={-1} className="outline-none">
      {editable && (
        <div className="mb-2 flex flex-wrap items-center justify-between gap-2">
          <SaveStatus state={autosave.state} lastSavedAt={autosave.lastSavedAt} onRetry={autosave.saveNow} />
          {recovered && <span className="text-[12.5px] text-amber-800">Recovered handwriting that was not saved before this page closed.</span>}
        </div>
      )}
      {conflict && (
        <Alert
          tone="warning"
          title="This page was changed on another device"
          action={
            <div className="flex gap-2">
              <Button size="sm" variant="secondary" onClick={async () => { await adoptServerVersion(conflict.serverRevision); const fresh = await api.rxpad.getPage(prescription.id, page.page_id); historyRef.current = createHistory(fresh.document.strokes); setHistory(historyRef.current) }}>Use saved version</Button>
              <Button size="sm" onClick={() => overwriteWith(conflict.serverRevision, toDocument(historyRef.current.strokes))}>Keep mine</Button>
            </div>
          }
        >
          Your handwriting is still on screen and stored on this device. Choose which version to keep.
        </Alert>
      )}
      <div className="overflow-x-auto pb-2">
        <PaperPage
          paper={prescription.paper}
          pageNumber={page.page_number}
          pageCount={pageCount}
          reference={`HRX-${prescription.id}`}
          status={prescription.status}
          showGuides={showGuides && editable}
          zoom={effectiveZoom}
        >
          <InkCanvas
            strokes={history.strokes}
            tool={tool}
            color={current.color}
            width={current.width}
            opacity={current.opacity}
            readOnly={!editable}
            allowFinger={allowFinger}
            zoom={effectiveZoom}
            eraserRadius={eraserSize}
            onStroke={(stroke) => apply((h) => addStroke(h, stroke))}
            onErase={(ids) => apply((h) => removeStrokes(h, ids))}
          />
        </PaperPage>
      </div>
      {editable && (
        <PadToolbar
          tool={tool}
          color={current.color}
          width={tool === "eraser" ? eraserSize : current.width}
          onTool={setTool}
          onColor={(color) => setOne({ color })}
          onWidth={(width) => (tool === "eraser" ? setEraserSize(width) : setOne({ width }))}
          canUndo={canUndo(history)}
          canRedo={canRedo(history)}
          onUndo={() => apply(undo)}
          onRedo={() => apply(redo)}
          onClear={onClear}
          zoom={effectiveZoom}
          onZoom={(value) => setZoom(Math.min(MAX_ZOOM, Math.max(MIN_ZOOM, Math.round(value * 100) / 100)))}
          showGuides={showGuides}
          onGuides={() => setShowGuides((value) => !value)}
          allowFinger={allowFinger}
          onAllowFinger={() => setAllowFinger((value) => !value)}
        />
      )}
      {confirmDialog}
    </div>
  )
}
