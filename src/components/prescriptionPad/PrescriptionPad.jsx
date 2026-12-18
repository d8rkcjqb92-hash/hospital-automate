import { useCallback, useEffect, useRef, useState } from "react"
import { ChevronLeft, ChevronRight, Download, FilePenLine, FileText, History, Plus, Printer, Trash2 } from "lucide-react"
import api from "../../services/api.js"
import { useRole } from "../../assets/context/RoleContext.jsx"
import { Alert, Badge, Button, Card, CardHeader, EmptyState, Modal, SkeletonRows, useConfirm, usePrompt } from "../ui"
import PageEditor from "./PageEditor.jsx"
import { downloadBlob, pdfFilename, printBlob } from "./pdfActions.js"

// "Digital Prescription Pad": the doctor's handwriting for one visit. It is a
// clinical document only; it never reaches the pharmacy, stock or billing, and
// is told apart from structured prescriptions on screen and on the PDF.

const STATUS_TONE = { Draft: "warning", Finalized: "info", Signed: "success", Voided: "danger" }

const latestLive = (rows) => {
  const live = rows.filter((row) => row.status !== "Voided")
  const pool = live.length ? live : rows
  return [...pool].sort((a, b) => String(b.created_at).localeCompare(String(a.created_at)))[0] || null
}

function HistoryList({ items }) {
  if (!items) return <SkeletonRows rows={3} />
  return (
    <ol className="space-y-2 text-sm">
      {items.map((entry) => (
        <li key={entry.id} className="rounded-lg border border-line px-3 py-2">
          <p className="font-medium capitalize text-ink-900">{entry.event.replace("_", " ")} · version {entry.version}</p>
          <p className="text-[13px] text-ink-500">
            {entry.actor?.name || "Unknown"} · {new Date(entry.created_at).toLocaleString()}
            {entry.pages.length > 0 && ` · ${entry.pages.length} page(s) kept`}
          </p>
          {entry.note && <p className="text-[13px] text-ink-700">{entry.note}</p>}
        </li>
      ))}
    </ol>
  )
}

export default function PrescriptionPad({ visit }) {
  const { activeRoleName } = useRole()
  const isDoctor = activeRoleName === "Doctor"
  const [confirm, confirmDialog] = useConfirm()
  const [promptText, promptDialog] = usePrompt()
  const [rx, setRx] = useState(null)
  const [others, setOthers] = useState([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState("")
  const [notice, setNotice] = useState("")
  const [pageIndex, setPageIndex] = useState(0)
  const [busy, setBusy] = useState("")
  const [preview, setPreview] = useState(null)
  const [historyOpen, setHistoryOpen] = useState(false)
  const [history, setHistory] = useState(null)
  const flushRef = useRef(null)
  const visitId = visit.apiId

  const load = useCallback(async (preferId) => {
    setLoading(true)
    setError("")
    try {
      const { results } = await api.rxpad.forVisit(visitId)
      const chosen = results.find((row) => row.id === preferId) || latestLive(results)
      setOthers(results)
      setRx(chosen ? await api.rxpad.get(chosen.id) : null)
      setPageIndex(0)
    } catch (failure) {
      setError(failure.message || "Could not load the prescription pad.")
    } finally {
      setLoading(false)
    }
  }, [visitId])

  useEffect(() => {
    load()
  }, [load])

  const registerFlush = useCallback((fn) => {
    flushRef.current = fn
  }, [])

  // Everything that leaves the page first makes sure its ink is on the server.
  const saved = async () => {
    const ok = flushRef.current ? await flushRef.current() : true
    if (ok) return true
    return confirm({
      title: "Handwriting not saved yet",
      message: "The latest strokes are stored on this device only. Continue anyway?",
      confirmLabel: "Continue",
      destructive: false,
    })
  }

  const run = async (name, action, done) => {
    setBusy(name)
    setError("")
    try {
      const result = await action()
      if (done) done(result)
    } catch (failure) {
      setError(failure.message || "That did not work.")
    } finally {
      setBusy("")
    }
  }

  const open = () => run("open", () => api.rxpad.open(visitId), (created) => { setRx(created); setOthers((rows) => [...rows, created]); setPageIndex(0) })

  const addPage = async () => {
    if (!(await saved())) return
    run("page", () => api.rxpad.addPage(rx.id), (updated) => { setRx(updated); setPageIndex(updated.pages.length - 1) })
  }

  const removePage = async () => {
    const page = rx.pages[pageIndex]
    const ok = await confirm({ title: "Delete this page?", message: `Page ${page.page_number} and its handwriting will be removed.`, confirmLabel: "Delete page", destructive: true })
    if (!ok) return
    run("page", async () => {
      await flushRef.current?.()
      return api.rxpad.removePage(rx.id, page.page_id)
    }, (updated) => { setRx(updated); setPageIndex(Math.min(pageIndex, updated.pages.length - 1)) })
  }

  const goTo = async (index) => {
    if (index === pageIndex || index < 0 || index >= rx.pages.length) return
    if (await saved()) setPageIndex(index)
  }

  const finalize = async () => {
    if (!(await saved())) return
    const ok = await confirm({ title: "Finalize this prescription?", message: "A finalized prescription can no longer be edited. Corrections are made as a new, auditable amendment.", confirmLabel: "Finalize", destructive: false })
    if (ok) run("finalize", () => api.rxpad.finalize(rx.id), (updated) => { setRx(updated); setNotice("Prescription finalized.") })
  }

  const sign = async () => {
    const ok = await confirm({ title: "Sign this prescription?", message: "Your signature and the time are recorded on the prescription.", confirmLabel: "Sign", destructive: false })
    if (ok) run("sign", () => api.rxpad.sign(rx.id), (updated) => { setRx(updated); setNotice("Prescription signed.") })
  }

  const amend = async () => {
    const ok = await confirm({ title: "Start an amendment?", message: "A copy opens as a new draft. The original stays exactly as it is.", confirmLabel: "Start amendment", destructive: false })
    if (ok) run("amend", () => api.rxpad.amend(rx.id), (created) => { setRx(created); setOthers((rows) => [...rows, created]); setPageIndex(0) })
  }

  const voidIt = async () => {
    const reason = await promptText({ title: "Cancel this prescription", label: "Reason for cancelling", multiline: true })
    if (!reason || !reason.trim()) return
    run("void", () => api.rxpad.void(rx.id, reason.trim()), (updated) => { setRx(updated); setNotice("Prescription cancelled.") })
  }

  const pdf = async (mode) => {
    if (rx.is_editable && !(await saved())) return
    run("pdf", () => api.rxpad.pdf(rx.id, { inline: mode === "preview" }), (blob) => {
      if (mode === "download") downloadBlob(blob, pdfFilename(rx.id))
      else if (mode === "print") printBlob(blob)
      else setPreview({ url: URL.createObjectURL(blob), blob })
    })
  }

  const showHistory = () => {
    setHistory(null)
    setHistoryOpen(true)
    api.rxpad.history(rx.id).then((data) => setHistory(data.results)).catch((failure) => { setHistoryOpen(false); setError(failure.message) })
  }

  const closePreview = () => {
    if (preview) URL.revokeObjectURL(preview.url)
    setPreview(null)
  }

  const title = "Digital Prescription Pad"
  const description = "Write the prescription by hand for this visit. Handwritten only: it is not sent to the pharmacy or billing."

  if (loading) return <Card><CardHeader title={title} description={description} /><div className="p-5"><SkeletonRows rows={3} /></div></Card>

  if (!rx) {
    return (
      <Card>
        <CardHeader title={title} description={description} />
        <div className="space-y-3 p-5">
          {error && <Alert tone="danger">{error}</Alert>}
          <EmptyState
            compact
            icon={FilePenLine}
            title="No handwritten prescription for this visit yet"
            description={isDoctor ? "Open the pad to write on paper-like pages with a stylus, finger or mouse." : "Only the visit's doctor can open the pad."}
          />
          {isDoctor && <div className="flex justify-center"><Button icon={FilePenLine} loading={busy === "open"} onClick={open}>Open prescription pad</Button></div>}
        </div>
      </Card>
    )
  }

  const page = rx.pages[pageIndex]
  const editable = rx.is_editable
  const locked = rx.status === "Finalized" || rx.status === "Signed"
  return (
    <Card>
      <CardHeader
        title={title}
        description={description}
        action={
          <div className="flex flex-wrap items-center gap-2">
            <Badge tone={STATUS_TONE[rx.status] || "neutral"}>{rx.status}</Badge>
            <Badge tone="neutral">HRX-{rx.id}{rx.amends ? ` · amends HRX-${rx.amends}` : ""}</Badge>
          </div>
        }
      />
      <div className="space-y-3 px-3 py-4 sm:px-5">
        {error && <Alert tone="danger">{error}</Alert>}
        {notice && <Alert tone="success">{notice}</Alert>}
        {rx.status === "Voided" && <Alert tone="danger" title="Cancelled">{rx.void_reason}</Alert>}
        {locked && !rx.can.write && <Alert tone="info">This prescription is final and read-only.</Alert>}
        {others.length > 1 && (
          <label className="flex items-center gap-2 text-[13px] text-ink-600">
            Document
            <select
              className="rounded-md border border-line px-2 py-1 text-sm"
              value={rx.id}
              onChange={(event) => load(Number(event.target.value))}
            >
              {others.map((row) => <option key={row.id} value={row.id}>HRX-{row.id} · {row.status}{row.amends ? " (amendment)" : ""}</option>)}
            </select>
          </label>
        )}

        <div className="flex flex-wrap items-center gap-2">
          <div className="flex items-center gap-1" role="group" aria-label="Pages">
            <Button variant="ghost" size="icon-sm" icon={ChevronLeft} aria-label="Previous page" disabled={pageIndex === 0} onClick={() => goTo(pageIndex - 1)} />
            <span className="min-w-24 text-center text-sm font-medium tabular-nums text-ink-800" aria-live="polite">Page {page.page_number} of {rx.pages.length}</span>
            <Button variant="ghost" size="icon-sm" icon={ChevronRight} aria-label="Next page" disabled={pageIndex >= rx.pages.length - 1} onClick={() => goTo(pageIndex + 1)} />
          </div>
          {editable && <Button size="sm" variant="secondary" icon={Plus} loading={busy === "page"} onClick={addPage}>Add page</Button>}
          {editable && rx.pages.length > 1 && <Button size="sm" variant="danger-ghost" icon={Trash2} onClick={removePage}>Delete page</Button>}
          <div className="ml-auto flex flex-wrap items-center gap-2">
            <Button size="sm" variant="secondary" icon={FileText} loading={busy === "pdf"} onClick={() => pdf("preview")}>Preview PDF</Button>
            <Button size="sm" variant="secondary" icon={Download} onClick={() => pdf("download")}>Download</Button>
            <Button size="sm" variant="secondary" icon={Printer} onClick={() => pdf("print")}>Print</Button>
            {rx.can.write && <Button size="sm" variant="ghost" icon={History} onClick={showHistory}>History</Button>}
            {!rx.can.write && rx.can.void && <Button size="sm" variant="ghost" icon={History} onClick={showHistory}>History</Button>}
          </div>
        </div>

        <PageEditor
          key={`${rx.id}-${page.page_id}`}
          prescription={rx}
          page={page}
          editable={editable}
          pageCount={rx.pages.length}
          registerFlush={registerFlush}
        />

        <div className="flex flex-wrap items-center justify-end gap-2 border-t border-line pt-3">
          {editable && <Button icon={FilePenLine} loading={busy === "finalize"} onClick={finalize}>Finalize</Button>}
          {rx.status === "Finalized" && rx.can.write && <Button variant="secondary" loading={busy === "sign"} onClick={sign}>Sign</Button>}
          {rx.can.amend && <Button variant="secondary" loading={busy === "amend"} onClick={amend}>Amend</Button>}
          {rx.can.void && rx.status !== "Voided" && <Button variant="danger-ghost" loading={busy === "void"} onClick={voidIt}>Cancel prescription</Button>}
          {rx.status === "Voided" && isDoctor && <Button icon={FilePenLine} loading={busy === "open"} onClick={() => open()}>Start a new pad</Button>}
        </div>
      </div>

      <Modal open={Boolean(preview)} onClose={closePreview} size="xl" title={`Prescription PDF · HRX-${rx.id}`}>
        {preview && <iframe title="Prescription PDF preview" src={preview.url} className="h-[75vh] w-full rounded-lg border border-line" />}
      </Modal>
      <Modal open={historyOpen} onClose={() => setHistoryOpen(false)} title="Prescription history">
        <HistoryList items={history} />
      </Modal>
      {confirmDialog}
      {promptDialog}
    </Card>
  )
}
