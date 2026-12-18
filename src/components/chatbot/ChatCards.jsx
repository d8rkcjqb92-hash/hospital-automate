import { useContext, useEffect, useState } from "react"
import { Link } from "react-router-dom"
import { CalendarDays, CalendarPlus, ChevronRight, Phone, UserRound } from "lucide-react"
import { useLanguage } from "../../assets/context/LanguageContext.jsx"
import { RoleContext } from "../../assets/context/RoleContext.jsx"
import { UPCOMING_STATUSES } from "../../config/appointmentStatus.js"
import api from "../../services/api.js"
import ManageAppointmentDialog, { canManageOnline } from "../patient/ManageAppointmentDialog.jsx"
import { selectedHospitalId } from "./chatSession.js"

// Cards under a reply. The reply's intent (decided by the server) picks the
// card; its data comes from the same endpoints as the portal pages, so the
// server's permission and release rules apply here too.

const MAX_APPOINTMENTS = 3
const BOOK = { to: "/patient/appointments?book=1", label: "Book appointment", icon: CalendarPlus }
const APPOINTMENT_INTENTS = new Set(["CHECK_APPOINTMENT", "CANCEL_APPOINTMENT", "RESCHEDULE_APPOINTMENT"])
const SUPPORT_INTENTS = new Set(["EMERGENCY", "SELF_HARM", "MEDICAL_ADVICE", "HOSPITAL_LOCATION"])

const PATIENT_LINKS = {
  BOOK_APPOINTMENT: BOOK,
  FIND_DOCTOR: BOOK,
  DOCTOR_AVAILABILITY: BOOK,
  BILLING_STATUS: { to: "/patient/bills", label: "My Bills" },
  PRESCRIPTION_HISTORY: { to: "/patient/prescriptions", label: "My Prescriptions" },
  LAB_RESULTS: { to: "/patient/lab-results", label: "My Lab Reports" },
}
const STAFF_APPOINTMENTS = { to: "/appointments", label: "Appointments", module: "Appointments", icon: CalendarDays }
const STAFF_LINKS = {
  BOOK_APPOINTMENT: STAFF_APPOINTMENTS,
  CHECK_APPOINTMENT: STAFF_APPOINTMENTS,
  CANCEL_APPOINTMENT: STAFF_APPOINTMENTS,
  RESCHEDULE_APPOINTMENT: STAFF_APPOINTMENTS,
  FIND_DOCTOR: { to: "/doctors", label: "Doctors", module: "Doctors" },
  DOCTOR_AVAILABILITY: { to: "/doctors", label: "Doctors", module: "Doctors" },
  PATIENT_PROFILE: { to: "/patients", label: "Patients", module: "Patients", icon: UserRound },
  BILLING_STATUS: { to: "/billing", label: "Billing", module: "Billing" },
  PRESCRIPTION_HISTORY: { to: "/prescription", label: "Prescription", module: "Prescriptions" },
  LAB_RESULTS: { to: "/laboratory", label: "Laboratory", module: "Laboratory" },
  MEDICINE_STOCK: { to: "/pharmacy", label: "Pharmacy", module: "Pharmacy" },
}

const CARD = "w-full rounded-xl border border-brand-200/15 bg-white/[0.07] text-[13px] text-white"
const ACTION =
  "inline-flex min-h-8 items-center gap-1.5 rounded-lg bg-white/10 px-2.5 py-1 text-xs font-medium text-brand-100 transition-colors hover:bg-white/20 hover:text-white"

function LinkCard({ link, onNavigate }) {
  const { t } = useLanguage()
  const Icon = link.icon
  return (
    <Link to={link.to} onClick={onNavigate} className={`${CARD} flex min-h-11 items-center gap-2.5 px-3 py-2 hover:bg-white/15`}>
      {Icon && <Icon size={16} className="shrink-0 text-brand-300" aria-hidden="true" />}
      <span className="flex-1 font-medium">{t(link.label)}</span>
      <ChevronRight size={16} className="shrink-0 text-brand-300" aria-hidden="true" />
    </Link>
  )
}

/** Loads once per card; {data, error}. */
function useLoaded(load, reloadKey) {
  const [state, setState] = useState({ data: null, error: "" })
  useEffect(() => {
    let isCurrent = true
    load().then(
      (data) => isCurrent && setState({ data, error: "" }),
      (error) => isCurrent && setState({ data: null, error: error.message }),
    )
    return () => {
      isCurrent = false
    }
    // `load` is a module-level function.
  }, [load, reloadKey])
  return state
}

const rowsOf = (data) => (Array.isArray(data) ? data : data?.results || [])
const whenOf = (row) => `${row.appointment_date} ${String(row.appointment_time || "").slice(0, 5)}`

async function loadUpcoming() {
  const rows = rowsOf(await api.appointments.list(selectedHospitalId()))
  return rows
    .filter((row) => UPCOMING_STATUSES.includes(row.status))
    .sort((a, b) => whenOf(a).localeCompare(whenOf(b)))
    .slice(0, MAX_APPOINTMENTS)
}

function formatWhen(row, language) {
  const day = new Date(`${row.appointment_date}T00:00`).toLocaleDateString(language === "hi" ? "hi-IN" : "en-GB", {
    weekday: "short", day: "2-digit", month: "short",
  })
  return `${day} · ${String(row.appointment_time || "").slice(0, 5)}`
}

function AppointmentsCard({ onNavigate }) {
  const { language, t } = useLanguage()
  const [changes, setChanges] = useState(0)
  const [notice, setNotice] = useState("")
  const [managing, setManaging] = useState(null)
  const { data, error } = useLoaded(loadUpcoming, changes)

  // The reply above already says it in words when the rows cannot be loaded.
  if (error || data?.length === 0) return <LinkCard link={BOOK} onNavigate={onNavigate} />
  return (
    <section className={CARD} aria-label={t("Upcoming appointments")}>
      {notice && <p role="status" className="border-b border-white/10 px-3 py-2 text-xs text-brand-100">{notice}</p>}
      {!data && <p className="px-3 py-3 text-xs text-brand-300">{t("Loading")}…</p>}
      <ul className="divide-y divide-white/10">
        {data?.map((row) => (
          <li key={row.id} className="px-3 py-2.5">
            <p className="font-medium">{row.doctor_name || t("Doctor")}</p>
            <p className="text-xs text-brand-200">{formatWhen(row, language)} · {t(row.status)}</p>
            {canManageOnline(row) && (
              <div className="mt-2 flex flex-wrap gap-2">
                <button type="button" className={ACTION} onClick={() => setManaging({ appointment: row, mode: "reschedule" })}>
                  {t("Reschedule")}
                </button>
                <button type="button" className={ACTION} onClick={() => setManaging({ appointment: row, mode: "cancel" })}>
                  {t("Cancel appointment")}
                </button>
              </div>
            )}
          </li>
        ))}
      </ul>
      <Link to="/patient/appointments" onClick={onNavigate} className="block border-t border-white/10 px-3 py-2 text-xs font-medium text-brand-200 hover:text-white">
        {t("My Appointments")}
      </Link>
      <ManageAppointmentDialog
        appointment={managing?.appointment}
        mode={managing?.mode}
        onClose={() => setManaging(null)}
        onChanged={(_, what) => {
          setNotice(t(what === "cancelled" ? "Your appointment was cancelled." : "Your appointment was moved."))
          setChanges((n) => n + 1)
        }}
      />
    </section>
  )
}

const loadMe = () => api.auth.patientMe()

/** The signed-in patient's own details; staff get a link to the patient list. */
function PatientCard() {
  const { t } = useLanguage()
  const { data, error } = useLoaded(loadMe)
  if (error || !data) return null
  const { patient, hospitals = [] } = data
  const uhid = hospitals.find((h) => h.id === selectedHospitalId())?.uhid
  const rows = [
    ["UHID", uhid],
    [t("Age"), patient.age],
    [t("Gender"), patient.gender && t(patient.gender)],
    [t("Phone"), patient.phone],
  ].filter(([, value]) => value !== undefined && value !== null && value !== "")
  return (
    <section className={`${CARD} px-3 py-2.5`} aria-label={t("My details")}>
      <p className="flex items-center gap-2 font-medium">
        <UserRound size={16} className="text-brand-300" aria-hidden="true" /> {patient.name}
      </p>
      <dl className="mt-1.5 grid grid-cols-[auto_1fr] gap-x-3 gap-y-0.5 text-xs">
        {rows.map(([label, value]) => (
          <div key={label} className="contents">
            <dt className="text-brand-300">{label}</dt>
            <dd>{value}</dd>
          </div>
        ))}
      </dl>
    </section>
  )
}

async function loadHospital() {
  const rows = rowsOf(await api.hospitals.directory())
  return rows.find((row) => row.id === selectedHospitalId()) || {}
}

/** How to reach a person: the selected hospital's own phone number. */
export function SupportCard() {
  const { t } = useLanguage()
  const { data, error } = useLoaded(loadHospital)
  if (!data && !error) return null
  const phone = data?.phone
  return (
    <section className={`${CARD} px-3 py-2.5`} aria-label={t("Talk to a person")}>
      <p className="font-medium">{data?.name || t("Front desk")}</p>
      {phone ? (
        <a href={`tel:${phone.replace(/[^\d+]/g, "")}`} className={`${ACTION} mt-2`}>
          <Phone size={14} aria-hidden="true" /> {t("Call {phone}", { phone })}
        </a>
      ) : (
        <p className="mt-1 text-xs text-brand-200">{t("Please ask at the hospital's front desk.")}</p>
      )}
    </section>
  )
}

export default function ChatCards({ intent, isPatient, onNavigate }) {
  // Outside the staff pages there is no role, and so no staff link.
  const role = useContext(RoleContext)
  if (SUPPORT_INTENTS.has(intent)) return <SupportCard />
  if (isPatient) {
    if (APPOINTMENT_INTENTS.has(intent)) return <AppointmentsCard onNavigate={onNavigate} />
    if (intent === "PATIENT_PROFILE") return <PatientCard />
    return PATIENT_LINKS[intent] ? <LinkCard link={PATIENT_LINKS[intent]} onNavigate={onNavigate} /> : null
  }
  const link = STAFF_LINKS[intent]
  return link && role?.canView(link.module) ? <LinkCard link={link} onNavigate={onNavigate} /> : null
}
