import { useEffect, useState } from "react"
import { SignInLink, useOpenSignIn } from "../components/auth/SignInDialog.jsx"
import {
  BedDouble,
  CalendarCheck,
  CalendarDays,
  CalendarPlus,
  ChartColumn,
  Droplet,
  FlaskConical,
  Hospital,
  ListOrdered,
  Lock,
  LogIn,
  Package,
  Pill,
  ReceiptIndianRupee,
  ShieldCheck,
  Siren,
  Stethoscope,
  UserRound,
  UsersRound,
} from "lucide-react"
import { Card, CardHeader, Modal } from "../components/ui"
import { eligibleRolesFor } from "../assets/context/RoleContext.jsx"
import { useLanguage } from "../assets/context/LanguageContext.jsx"
import heroDoctor from "../assets/hero-doctor.webp"
import "./GuestHome.css"

/*
 * Home page for visitors who have not signed in. It mirrors the staff home
 * layout so the hospital's services are visible, but it shows no figures
 * and offers no create/add actions: the only action is booking an
 * appointment. Every department tile explains who may work there.
 */

const GLANCE = [
  { emoji: "🧑‍🤝‍🧑", label: "Patients registered today" },
  { emoji: "📅", label: "Appointments today" },
  { emoji: "🕒", label: "Waiting in queue" },
  { emoji: "🛏️", label: "Beds available" },
]

/* 3D-style icons for the department tiles; tiles without one keep the line icon. */
const DEPARTMENT_EMOJI = {
  Patients: "🧑‍🤝‍🧑",
  Appointments: "📅",
  Nurses: "👩‍⚕️",
  IPD: "🛏️",
  Emergency: "🚑",
  Laboratory: "🧪",
  Pharmacy: "💊",
  BloodBank: "🩸",
  Billing: "🧾",
  Inventory: "📦",
  Reports: "📊",
}
const EMOJI_SHADOW = { filter: "drop-shadow(0 3px 4px rgb(0 0 0 / 0.35))" }

export const GUEST_DEPARTMENTS = [
  { module: "Patients", icon: UsersRound, title: "Patients", text: "Registration and patient records." },
  { module: "Appointments", icon: CalendarDays, title: "Appointments", text: "Bookings and the daily schedule." },
  { module: "Queue", icon: ListOrdered, title: "OPD queue", text: "Tokens and consultation flow." },
  { module: "Doctors", icon: Stethoscope, title: "Consultation", text: "Doctors' clinical work." },
  { module: "Nurses", icon: UserRound, title: "Nursing", text: "Vitals, nursing notes and medication rounds." },
  { module: "IPD", icon: BedDouble, title: "Wards and beds", text: "Admissions, beds and discharge." },
  { module: "Emergency", icon: Siren, title: "Emergency", text: "Triage and emergency care." },
  { module: "Laboratory", icon: FlaskConical, title: "Laboratory", text: "Samples, results and reports." },
  { module: "Pharmacy", icon: Pill, title: "Pharmacy", text: "Dispensing and medicine stock." },
  { module: "BloodBank", icon: Droplet, title: "Blood bank", text: "Blood stock and requests." },
  { module: "Billing", icon: ReceiptIndianRupee, title: "Billing", text: "Invoices and payments." },
  { module: "Inventory", icon: Package, title: "Inventory", text: "Store, suppliers and purchase orders." },
  { module: "Reports", icon: ChartColumn, title: "Reports", text: "Hospital statistics." },
]

const STEPS = [
  { icon: Hospital, title: "Select hospital", text: "Pick where you want to be seen." },
  { icon: Stethoscope, title: "Select doctor", text: "Choose a department and doctor." },
  { icon: CalendarCheck, title: "Choose a slot", text: "Pick a date and an available time." },
  { icon: ShieldCheck, title: "Confirm", text: "Sign in to confirm the booking." },
]

const primaryLink =
  "inline-flex h-11 items-center gap-2.5 rounded-[10px] bg-[#ffffff] px-5 text-sm font-semibold text-[#0a4f55] shadow-[0_6px_16px_-8px_rgb(0_0_0/0.5)] hover:bg-[#e6f7f8] sm:h-[55px] sm:px-[22px] sm:text-[17px]"
/* Sign-in opens by itself once per visit (browser tab), after this delay. */
const SIGN_IN_POPUP_DELAY_MS = 2500
const SIGN_IN_POPUP_KEY = "hms.guestSignInPopupShown"

function useSignInPopup() {
  const openSignIn = useOpenSignIn()

  useEffect(() => {
    if (sessionStorage.getItem(SIGN_IN_POPUP_KEY)) return undefined
    const timer = setTimeout(() => {
      // Never replace a dialog the visitor already has open: another sign-in
      // form, a department message, the menu or the chat.
      if (document.querySelector("[role='dialog']")) return
      sessionStorage.setItem(SIGN_IN_POPUP_KEY, "1")
      openSignIn("/patient-login")
    }, SIGN_IN_POPUP_DELAY_MS)
    return () => clearTimeout(timer)
  }, [openSignIn])
}

function GuestHome() {
  const { t } = useLanguage()
  const [locked, setLocked] = useState(null)
  const roles = locked ? eligibleRolesFor(locked.module) : []
  useSignInPopup()

  return (
    <div className="space-y-8">
      <section className="guest-hero relative overflow-hidden rounded-2xl px-6 py-10 text-white sm:min-h-[342px] sm:pb-[30px] sm:pl-[42px] sm:pr-10 sm:pt-[62px]">
        <img
          src={heroDoctor}
          alt=""
          aria-hidden="true"
          className="guest-hero__doctor pointer-events-none absolute bottom-0 right-0 hidden h-[340px] w-auto select-none xl:block"
        />
        <div className="relative">
        <p className="text-xs font-semibold uppercase tracking-[0.12em] text-white/85 sm:text-[15px]">{t("Hospital services")}</p>
        <h1 className="mt-3 max-w-3xl text-3xl font-bold leading-tight tracking-tight sm:mt-[18px] sm:text-[44px]">
          {t("Your care, organised in one place")}
        </h1>
        <p className="mt-4 max-w-xl text-[15px] leading-7 text-white/90 sm:mt-[14px] sm:max-w-[700px] sm:text-[19px] sm:leading-[31px]">
          {t("Book an appointment, then sign in to follow your visits, prescriptions, reports and bills.")}
        </p>
        <div className="mt-7 flex flex-wrap gap-3 sm:mt-[24px] sm:gap-5">
          <SignInLink to="/patient-login?next=book" className={primaryLink}>
            <CalendarPlus size={20} aria-hidden="true" />{" "}{t("Book appointment")}
          </SignInLink>
        </div>
        </div>
      </section>

      <section aria-label={t("Today at a glance")} className="grid grid-cols-2 gap-3 sm:gap-5 xl:grid-cols-4">
        {GLANCE.map((tile) => (
          <div key={tile.label} className="guest-glass flex min-h-[118px] items-center gap-4 rounded-2xl px-5 py-4">
            <span className="shrink-0 text-[44px] leading-none sm:text-[52px]" style={EMOJI_SHADOW} aria-hidden="true">
              {tile.emoji}
            </span>
            <div className="min-w-0">
              <p className="text-sm font-semibold text-white sm:text-[16px]">{t(tile.label)}</p>
              <p className="mt-1 text-2xl font-semibold leading-none text-white">—</p>
              <p className="mt-1.5 text-xs text-white/85 sm:text-[15px]">{t("Sign in to see")}</p>
            </div>
          </div>
        ))}
      </section>

      <section aria-labelledby="guest-departments">
        <h2 id="guest-departments" className="mb-1 text-base font-bold text-white sm:text-[22px]">
          {t("Departments")}
        </h2>
        <p className="mb-5 text-sm text-white/85 sm:text-[17px]">{t("Work in each department opens after the right staff member signs in.")}</p>
        <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 sm:gap-5 lg:grid-cols-3 xl:grid-cols-4">
          {GUEST_DEPARTMENTS.map((dept) => (
            <button
              key={dept.module}
              type="button"
              onClick={() => setLocked(dept)}
              className="guest-glass group flex min-h-[96px] items-center gap-4 rounded-2xl px-5 py-4 text-left transition-colors hover:border-[#7fe3e8]"
            >
              <span className="flex h-[58px] w-[58px] shrink-0 items-center justify-center rounded-xl bg-[#08474d]/80 text-white">
                {DEPARTMENT_EMOJI[dept.module] ? (
                  <span className="text-[34px] leading-none" style={EMOJI_SHADOW} aria-hidden="true">{DEPARTMENT_EMOJI[dept.module]}</span>
                ) : (
                  <dept.icon size={30} strokeWidth={2.2} aria-hidden="true" />
                )}
              </span>
              <span className="min-w-0 flex-1">
                <span className="flex items-center gap-1.5 text-base font-bold text-white sm:text-[19px]">
                  {t(dept.title)}
                  <Lock size={13} className="sr-only" aria-label={t("Sign-in required")} />
                </span>
                <span className="mt-1 block truncate text-sm text-white/90 sm:text-[16px]">{dept.text}</span>
              </span>
            </button>
          ))}
        </div>
      </section>

      <Card>
        <CardHeader title={t("How booking works")} description="You can see the steps before signing in." />
        <ol className="grid grid-cols-1 gap-6 px-5 py-6 sm:grid-cols-2 lg:grid-cols-4">
          {STEPS.map(({ icon: Icon, title, text }, i) => (
            <li key={title} className="flex gap-3">
              <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full bg-brand-600 text-sm font-semibold text-white">
                {i + 1}
              </span>
              <div>
                <p className="flex items-center gap-1.5 font-medium text-ink-900">
                  <Icon size={15} className="text-ink-400" aria-hidden="true" /> {t(title)}
                </p>
                <p className="mt-0.5 text-sm text-ink-500">{text}</p>
              </div>
            </li>
          ))}
        </ol>
      </Card>

      <Modal
        open={Boolean(locked)}
        onClose={() => setLocked(null)}
        title={t("You are not eligible for this work")}
        description={locked?.title}
        size="sm"
        footer={
          <>
            <button
              type="button"
              onClick={() => setLocked(null)}
              className="inline-flex h-10 items-center rounded-lg border border-line-strong bg-white px-4 text-sm font-medium text-ink-800 hover:bg-ink-50"
            >
              {t("Close")}
            </button>
            <SignInLink
              to="/staff-login"
              onClick={() => setLocked(null)}
              className="inline-flex h-10 items-center gap-2 rounded-lg bg-brand-600 px-4 text-sm font-medium text-white hover:bg-brand-700"
            >
              <LogIn size={16} aria-hidden="true" />{" "}{t("Staff sign in")}
            </SignInLink>
          </>
        }
      >
        <p className="text-sm leading-6 text-ink-700">
          {locked?.title}{" "}{t("work is only for")}{" "}<strong>{roles.join(", ")}</strong>{t(". Please sign in with an account that has one of these roles.")}
        </p>
      </Modal>
    </div>
  )
}

export default GuestHome
