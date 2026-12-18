import { PAGE_HEIGHT, PAGE_WIDTH } from "./inkModel.js"

// The paper under the ink. Positions are page units (794 x 1123) and match the
// server's PDF (backend/rxpad/pdf.py), so the page on screen and the printed
// page agree. Every value is the hospital's own data from the API; a missing
// value is left out, never made up.

const TEAL = "#0f766e"
export const HEADER_BOTTOM = 215
export const SIGNATURE_TOP = 1010

const GUIDES = [
  { label: "Diagnosis", y: 232 },
  { label: "Medicines", y: 334 },
  { label: "Dosage · Frequency · Duration", y: 572 },
  { label: "Instructions", y: 674 },
  { label: "Tests", y: 776 },
  { label: "Advice", y: 844 },
  { label: "Follow-up", y: 934 },
]

const abs = (style) => ({ position: "absolute", ...style })

function ageGender(patient) {
  return [patient.age != null ? `${patient.age} yrs` : "", patient.gender].filter(Boolean).join(" / ")
}

function formatDate(iso) {
  const date = new Date(iso)
  return Number.isNaN(date.getTime())
    ? ""
    : date.toLocaleString("en-IN", { day: "2-digit", month: "short", year: "numeric", hour: "2-digit", minute: "2-digit" })
}

export default function PaperPage({ paper, pageNumber, pageCount, reference, status, showGuides, zoom, children }) {
  const rules = []
  for (let y = HEADER_BOTTOM + 28; y < SIGNATURE_TOP - 10; y += 34) rules.push(y)
  const mark = status === "Draft" ? "DRAFT" : status === "Voided" ? "VOID" : ""
  return (
    <div style={{ width: PAGE_WIDTH * zoom, height: PAGE_HEIGHT * zoom }} className="mx-auto shadow-lg ring-1 ring-black/10">
      <div
        data-testid="paper"
        style={{ width: PAGE_WIDTH, height: PAGE_HEIGHT, transform: `scale(${zoom})`, transformOrigin: "top left", background: "#fffefb", position: "relative", overflow: "hidden", fontFamily: "Helvetica, Arial, sans-serif" }}
      >
        {mark && (
          <div aria-hidden="true" style={abs({ left: 150, top: 470, fontSize: 190, fontWeight: 700, color: "rgba(0,0,0,0.05)", transform: "rotate(-35deg)", pointerEvents: "none" })}>
            {mark}
          </div>
        )}
        <div style={abs({ left: 40, top: 34, fontSize: 21, fontWeight: 700, color: TEAL })}>{paper.hospital.name}</div>
        <div style={abs({ left: 40, top: 60, fontSize: 10.5, color: "#59616b", lineHeight: "14.5px" })}>
          {paper.hospital.lines.map((line) => <div key={line}>{line}</div>)}
        </div>
        <div style={abs({ right: 40, top: 36, textAlign: "right" })}>
          <div style={{ fontSize: 14.5, fontWeight: 700, color: "#111" }}>{paper.doctor.name}</div>
          <div style={{ fontSize: 10.5, color: "#59616b", lineHeight: "14.5px" }}>
            {paper.doctor.lines.map((line) => <div key={line}>{line}</div>)}
          </div>
        </div>
        <div style={abs({ left: 40, right: 40, top: 106, borderTop: `1.5px solid ${TEAL}` })} />
        <div style={abs({ left: 40, top: 114, fontSize: 9, fontWeight: 700, color: "#59616b" })}>Patient</div>
        <div style={abs({ left: 40, top: 127, fontSize: 14, fontWeight: 700 })}>{paper.patient.name}</div>
        <div style={abs({ left: 40, top: 147, fontSize: 10.5, lineHeight: "14.5px" })}>
          {paper.patient.uhid && <div>UHID: {paper.patient.uhid}</div>}
          {ageGender(paper.patient) && <div>{ageGender(paper.patient)}</div>}
        </div>
        <div style={abs({ right: 40, top: 114, textAlign: "right", fontSize: 10.5, lineHeight: "14.5px" })}>
          <div style={{ fontSize: 9, fontWeight: 700, color: "#59616b" }}>Visit</div>
          <div style={{ marginTop: 2 }}>Visit ID: {paper.visit.id}</div>
          <div>Date: {formatDate(paper.visit.date)}</div>
        </div>
        {paper.vitals && <div style={abs({ left: 40, top: 186, fontSize: 10.5, color: "#59616b" })}>{paper.vitals}</div>}
        <div style={abs({ left: 40, right: 40, top: HEADER_BOTTOM - 8, borderTop: "1px solid #d2dce0" })} />
        {rules.map((y) => <div key={y} style={abs({ left: 40, right: 40, top: y, borderTop: "1px solid #e6edef" })} />)}
        <div style={abs({ left: 86, top: HEADER_BOTTOM, height: SIGNATURE_TOP - 10 - HEADER_BOTTOM, borderLeft: "1px solid #f3c7c7" })} />
        {showGuides && GUIDES.map((guide) => (
          <div key={guide.label} aria-hidden="true" style={abs({ left: 94, top: guide.y, fontSize: 11, letterSpacing: 0.4, color: "#a9b8bd", textTransform: "uppercase" })}>
            {guide.label}
          </div>
        ))}
        <div style={abs({ right: 40, width: 220, top: SIGNATURE_TOP + 40, borderTop: "1px solid #59616b" })} />
        <div style={abs({ right: 40, top: SIGNATURE_TOP + 44, fontSize: 10, color: "#59616b" })}>Doctor&apos;s signature</div>
        <div style={abs({ left: 40, right: 40, top: 1080, borderTop: "1px solid #d2dce0" })} />
        <div style={abs({ left: 40, top: 1086, fontSize: 9.5, color: "#59616b" })}>
          {[paper.hospital.name, paper.hospital.lines[0]].filter(Boolean).join(" · ")}
        </div>
        <div style={abs({ right: 40, top: 1086, fontSize: 10, fontWeight: 700, color: "#59616b" })}>Page {pageNumber} of {pageCount}</div>
        <div style={abs({ left: 40, top: 1101, fontSize: 8.5, color: "#59616b" })}>{reference} · Handwritten prescription · {status}</div>
        <div style={abs({ inset: 0 })}>{children}</div>
      </div>
    </div>
  )
}
