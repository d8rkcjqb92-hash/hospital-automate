import { Outlet, NavLink, useLocation } from "react-router-dom"
import { Suspense, useEffect, useState } from "react"
import { Eye, Menu, X } from "lucide-react"
import { useAuth } from "../assets/context/AuthContext.jsx"
import { useLanguage } from "../assets/context/LanguageContext.jsx"
import { useHospitals } from "../assets/context/HospitalsContext.jsx"
import { usePatient } from "../assets/context/PatientContext.jsx"
import { ACTIVE_TILE, BrandMark, SIDEBAR_SURFACE } from "../components/Sidebar.jsx"
import { PageLoading } from "../components/LoadingSpinner.jsx"
import ErrorBoundary from "../components/ErrorBoundary.jsx"
import { HeaderActions } from "../components/HeaderMenus.jsx"
import HospitalChatbot from "../components/chatbot/HospitalChatbot.jsx"

// Same colourful 3D-style emoji icons as the staff sidebar.
const patientRoutes = [
  { path: "/patient", label: "Home", emoji: "🏠", end: true },
  { path: "/patient/appointments", label: "My Appointments", emoji: "📅" },
  { path: "/patient/queue", label: "My Queue / Token", emoji: "🎫" },
  { path: "/patient/documents", label: "My Medical Records", emoji: "🗂️" },
  { path: "/patient/records", label: "My Health Records", emoji: "❤️" },
  { path: "/patient/prescriptions", label: "My Prescriptions", emoji: "💊" },
  { path: "/patient/lab-results", label: "My Lab Reports", emoji: "🧪" },
  { path: "/patient/bills", label: "My Bills", emoji: "🧾" },
  { path: "/patient/consent", label: "Notifications / Consent", emoji: "🔔" },
]
const EMOJI_SHADOW = { filter: "drop-shadow(0 3px 4px rgb(0 0 0 / 0.35))" }

export default function PatientLayout() {
  const location = useLocation()
  const { t } = useLanguage()
  const { hospitals } = useHospitals()
  const { selectedHospital, selectHospital } = usePatient()
  const { patient, proxy } = useAuth()
  const [sidebarOpen, setSidebarOpen] = useState(false)

  // Records, appointments and consent are per hospital. Keep the selection
  // on a hospital this patient is registered at; pick it automatically when
  // there is only one.
  const myHospitals = hospitals.filter((hospital) => hospital.registered)
  useEffect(() => {
    if (myHospitals.length === 0) return
    const valid = selectedHospital && myHospitals.some((h) => String(h.id) === String(selectedHospital.id))
    if (!valid) selectHospital(myHospitals[0])
  }, [myHospitals, selectedHospital, selectHospital])

  // Close the drawer on navigation and on Escape.
  useEffect(() => setSidebarOpen(false), [location.pathname])
  useEffect(() => {
    if (!sidebarOpen) return undefined
    const onKey = (e) => e.key === "Escape" && setSidebarOpen(false)
    document.addEventListener("keydown", onKey)
    return () => document.removeEventListener("keydown", onKey)
  }, [sidebarOpen])

  const current = patientRoutes.find((r) => (r.end ? location.pathname === r.path : location.pathname.startsWith(r.path)))
  useEffect(() => {
    document.title = current ? `${t(current.label)} · Patient portal` : "Patient portal"
  }, [current, t])

  const sidebar = (
    <>
      <div className="border-b border-white/10 px-5 pb-5 pt-5">
        <BrandMark />
        {myHospitals.length > 1 ? (
          <div className="mt-4">
            <label htmlFor="patient-hospital" className="hms-label text-white/80!">{t("Select Hospital")}</label>
            <select
              id="patient-hospital"
              value={selectedHospital?.id || ""}
              onChange={(e) => selectHospital(myHospitals.find((h) => String(h.id) === e.target.value))}
              className="hms-input w-full"
            >
              {myHospitals.map((hospital) => (
                <option key={hospital.id} value={hospital.id}>{hospital.name}</option>
              ))}
            </select>
          </div>
        ) : (
          selectedHospital && (
            <p className="mt-4 rounded-lg bg-white/10 px-3 py-2 text-[13px] font-medium text-white ring-1 ring-white/15">🏥 {selectedHospital.name}</p>
          )
        )}
      </div>

      <nav aria-label="Patient portal" className="flex-1 space-y-1 overflow-y-auto px-3 py-3 [scrollbar-color:rgb(255_255_255/0.15)_transparent]">
        {patientRoutes.map((route) => (
          <NavLink
            key={route.path}
            to={route.path}
            end={route.end}
            className={({ isActive }) =>
              `group flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-medium transition-all ${
                isActive ? ACTIVE_TILE : "text-white/85 hover:bg-white/10 hover:text-white"
              }`
            }
          >
            <span className="shrink-0 text-[20px] leading-none transition-transform group-hover:scale-110" style={EMOJI_SHADOW} aria-hidden="true">
              {route.emoji}
            </span>
            <span className="truncate">{t(route.label)}</span>
          </NavLink>
        ))}
      </nav>

    </>
  )

  return (
    <div className="min-h-screen">
      <a
        href="#patient-main"
        className="sr-only focus:not-sr-only focus:fixed focus:left-4 focus:top-3 focus:z-[80] focus:rounded-lg focus:bg-brand-700 focus:px-4 focus:py-2 focus:text-sm focus:font-medium focus:text-white"
      >
        {t("Skip to main content")}
      </a>

      {/* Desktop sidebar */}
      <aside className={`fixed inset-y-0 left-0 z-30 hidden w-64 flex-col border-r border-[#2a8f95]/50 shadow-[4px_0_24px_-12px_rgb(0_0_0/0.5)] lg:flex ${SIDEBAR_SURFACE}`}>{sidebar}</aside>

      {/* Top bar: page title, then notifications and the profile menu */}
      <header className="hms-surface-dark sticky top-0 z-20 flex h-16 items-center gap-3 border-b border-line px-4 sm:px-6 lg:ml-64 lg:px-8">
        <button
          type="button"
          onClick={() => setSidebarOpen(true)}
          className="-ml-1 rounded-lg p-2 text-ink-700 hover:bg-ink-100 lg:hidden"
          aria-label="Open navigation menu"
        >
          <Menu size={20} aria-hidden="true" />
        </button>
        <p className="min-w-0 flex-1 truncate text-sm font-semibold text-ink-900">{current ? t(current.label) : "Patient portal"}</p>
        <HeaderActions hospitalId={selectedHospital?.id} />
      </header>
      {sidebarOpen && (
        <div className="fixed inset-0 z-50 lg:hidden" role="dialog" aria-modal="true" aria-label="Navigation">
          <div className="absolute inset-0 bg-ink-950/45 animate-fade-in" onClick={() => setSidebarOpen(false)} aria-hidden="true" />
          <aside className={`absolute inset-y-0 left-0 flex w-[min(18rem,85vw)] flex-col shadow-2xl animate-fade-in ${SIDEBAR_SURFACE}`}>
            <button
              type="button"
              onClick={() => setSidebarOpen(false)}
              className="absolute right-3 top-4 rounded-lg p-2 text-white/80 hover:bg-white/10 hover:text-white"
              aria-label="Close navigation menu"
            >
              <X size={18} aria-hidden="true" />
            </button>
            {sidebar}
          </aside>
        </div>
      )}

      <main id="patient-main" tabIndex={-1} className="hms-surface-dark hms-page-dark outline-none lg:pl-64">
        <div className="mx-auto w-full max-w-6xl px-4 py-5 sm:px-6 sm:py-6 lg:px-8">
          {proxy && (
            <div role="status" className="mb-5 flex items-start gap-2.5 rounded-lg border border-amber-200 bg-amber-50 px-4 py-3 text-[13px] text-amber-900">
              <Eye size={16} className="mt-0.5 shrink-0" aria-hidden="true" />
              <p>
                You are viewing <strong>{patient?.name || "the patient"}</strong>&apos;s records as{" "}
                {proxy.name} ({proxy.relationship}). View only: you cannot sign, upload, share or change anything.
              </p>
            </div>
          )}
          <ErrorBoundary resetKey={location.pathname}>
            <Suspense fallback={<PageLoading />}>
              <Outlet />
            </Suspense>
          </ErrorBoundary>
        </div>
      </main>
      {/* Family members are view-only: the server refuses their questions. */}
      {!proxy && <HospitalChatbot audience="patient" />}
    </div>
  )
}
