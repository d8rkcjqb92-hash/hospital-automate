import { useEffect, useState } from "react"
import { Droplets, HeartPulse, Stethoscope } from "lucide-react"
import api from "../../services/api.js"
import { Alert, Card, EmptyState, PageHeader, SkeletonRows, StatusBadge, TableWrap } from "../../components/ui"
import { useLanguage } from "../../assets/context/LanguageContext.jsx"
import { useRefreshTick } from "../../hooks/useRefreshTick.js"

const LOADING = { status: "loading", rows: [] }

const formatDate = (value) => {
  if (!value) return "—"
  return new Date(value).toLocaleDateString("en-GB", { day: "2-digit", month: "short", year: "numeric" })
}
const show = (value, suffix = "") => (value === null || value === undefined || value === "" ? "—" : `${value}${suffix}`)
const bloodPressure = (row) => (row.systolic_bp && row.diastolic_bp ? `${row.systolic_bp}/${row.diastolic_bp}` : "—")

// One section never hides another: each loads on its own and reports its own failure.
function useSection(load, deps) {
  const [section, setSection] = useState(LOADING)
  useEffect(() => {
    let active = true
    load()
      .then((data) => active && setSection({ status: "ready", rows: data?.results || [] }))
      .catch(() => active && setSection({ status: "error", rows: [] }))
    return () => { active = false }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, deps)
  return section
}

function Section({ id, title, icon, section, errorText, emptyText, children }) {
  return (
    <section aria-labelledby={id} className="space-y-3">
      <h2 id={id} className="text-lg font-semibold text-ink-900">{title}</h2>
      {section.status === "loading" ? (
        <Card><SkeletonRows rows={2} /></Card>
      ) : section.status === "error" ? (
        <Alert tone="warning">{errorText}</Alert>
      ) : section.rows.length === 0 ? (
        <Card><EmptyState icon={icon} title={emptyText} /></Card>
      ) : children}
    </section>
  )
}

function PatientHealthRecords() {
  const { t } = useLanguage()
  const refreshTick = useRefreshTick()
  const vitals = useSection(() => api.patientRecords.vitals(), [refreshTick])
  const consultations = useSection(() => api.patientRecords.consultations(), [refreshTick])
  const bloodRequests = useSection(() => api.patientRecords.bloodRequests(), [refreshTick])

  return (
    <div className="space-y-8">
      <PageHeader
        className="mb-0!"
        title={t("My health records")}
        description={t("Your vitals, consultation summaries and blood requests, as recorded by your hospital.")}
      />

      <Section id="records-vitals" title={t("Vitals")} icon={HeartPulse} section={vitals}
        errorText={t("Vitals could not be loaded.")} emptyText={t("No vitals recorded yet")}>
        <Card className="overflow-hidden">
          <TableWrap>
            <table className="hms-table">
              <thead>
                <tr>
                  <th scope="col">{t("Date")}</th>
                  <th scope="col">{t("Blood pressure")}</th>
                  <th scope="col">{t("Pulse")}</th>
                  <th scope="col">{t("Temperature")}</th>
                  <th scope="col">{t("SpO₂")}</th>
                  <th scope="col">{t("Weight")}</th>
                </tr>
              </thead>
              <tbody>
                {vitals.rows.map((row) => (
                  <tr key={row.id}>
                    <td>
                      <span className="block">{formatDate(row.recorded_at)}</span>
                      {row.hospital_name && <span className="block text-xs text-ink-500">{row.hospital_name}</span>}
                    </td>
                    <td className="tabular-nums">{bloodPressure(row)}</td>
                    <td className="tabular-nums">{show(row.heart_rate)}</td>
                    <td className="tabular-nums">{show(row.temperature, " °C")}</td>
                    <td className="tabular-nums">{show(row.spo2, " %")}</td>
                    <td className="tabular-nums">{show(row.weight, " kg")}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </TableWrap>
        </Card>
      </Section>

      <Section id="records-consultations" title={t("Consultation summaries")} icon={Stethoscope} section={consultations}
        errorText={t("Consultation summaries could not be loaded.")} emptyText={t("No consultation summaries yet")}>
        <ul className="space-y-3">
          {consultations.rows.map((row) => (
            <li key={row.id}>
              <Card className="space-y-2 px-5 py-4">
                <div>
                  <p className="font-semibold text-ink-900">
                    {row.doctor_name ? `Dr. ${row.doctor_name.replace(/^Dr\.?\s*/i, "")}` : t("Consultation")}
                  </p>
                  <p className="text-[13px] text-ink-500">
                    {formatDate(row.signed_at)}{row.hospital_name ? ` · ${row.hospital_name}` : ""}
                  </p>
                </div>
                {row.chief_complaint && <p className="text-sm"><span className="font-medium">{t("Complaint")}: </span>{row.chief_complaint}</p>}
                {row.examination && <p className="text-sm"><span className="font-medium">{t("Examination")}: </span>{row.examination}</p>}
                {(row.diagnoses || []).length > 0 && (
                  <p className="text-sm"><span className="font-medium">{t("Diagnosis")}: </span>{row.diagnoses.join(", ")}</p>
                )}
                {row.assessment && <p className="text-sm"><span className="font-medium">{t("Assessment")}: </span>{row.assessment}</p>}
                {row.plan && <p className="text-sm"><span className="font-medium">{t("Plan")}: </span>{row.plan}</p>}
              </Card>
            </li>
          ))}
        </ul>
      </Section>

      <Section id="records-blood" title={t("Blood requests")} icon={Droplets} section={bloodRequests}
        errorText={t("Blood requests could not be loaded.")} emptyText={t("No blood requests")}>
        <Card className="overflow-hidden">
          <TableWrap>
            <table className="hms-table">
              <thead>
                <tr>
                  <th scope="col">{t("Requested on")}</th>
                  <th scope="col">{t("Blood group")}</th>
                  <th scope="col">{t("Component")}</th>
                  <th scope="col" className="num">{t("Units")}</th>
                  <th scope="col">{t("Status")}</th>
                </tr>
              </thead>
              <tbody>
                {bloodRequests.rows.map((row) => (
                  <tr key={row.id}>
                    <td>
                      <span className="block">{formatDate(row.created_at)}</span>
                      {row.hospital_name && <span className="block text-xs text-ink-500">{row.hospital_name}</span>}
                    </td>
                    <td>{show(row.blood_group)}</td>
                    <td>{show(row.component)}</td>
                    <td className="num">{show(row.units)}</td>
                    <td><StatusBadge status={row.status} /></td>
                  </tr>
                ))}
              </tbody>
            </table>
          </TableWrap>
        </Card>
      </Section>
    </div>
  )
}

export default PatientHealthRecords
