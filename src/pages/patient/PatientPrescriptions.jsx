import { useEffect, useState } from "react"
import { Pill } from "lucide-react"
import { useAuth } from "../../assets/context/AuthContext.jsx"
import api from "../../services/api.js"
import { Alert, Card, EmptyState, SegmentedControl, SkeletonRows, StatusBadge, TableWrap, PageHeader } from "../../components/ui"
import { useLanguage } from "../../assets/context/LanguageContext.jsx"
import { useRefreshTick } from "../../hooks/useRefreshTick.js"

// Prescription.status is free text; these are the values the staff pages set.
const FILTERS = {
  all: () => true,
  current: (p) => ["Confirmed", "Pending", "Partially Dispensed"].includes(p.status),
  dispensed: (p) => p.status === "Dispensed",
  cancelled: (p) => p.status === "Cancelled",
}

function PatientPrescriptions() {
  const { t } = useLanguage()
  const { patient } = useAuth()
  const [prescriptions, setPrescriptions] = useState([])
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState(null)
  const [filter, setFilter] = useState("all")
  // Handwritten (pad) prescriptions the hospital has finished. null = not loaded yet.
  const [handwritten, setHandwritten] = useState(null)
  const [handwrittenError, setHandwrittenError] = useState(false)

  const refreshTick = useRefreshTick()
  useEffect(() => {
    if (!patient?.id) return

    const fetchPrescriptions = async () => {
      if (!refreshTick) setLoading(true)
      try {
        const data = await api.clinical.prescriptions.list({ patientId: patient.id })
        setPrescriptions(data?.results || data || [])
      } catch (err) {
        setError(err.message)
      } finally {
        setLoading(false)
      }
    }

    const fetchHandwritten = async () => {
      try {
        const data = await api.rxpad.forPatient(patient.id)
        setHandwritten(data?.results || [])
        setHandwrittenError(false)
      } catch {
        // Never show "none" for a list that could not be loaded.
        setHandwrittenError(true)
      }
    }

    fetchPrescriptions()
    fetchHandwritten()
  }, [patient?.id, refreshTick])

  const openHandwrittenPdf = async (id) => {
    try {
      const blob = await api.rxpad.pdf(id, { inline: true })
      const url = URL.createObjectURL(blob)
      window.open(url, "_blank", "noopener")
      setTimeout(() => URL.revokeObjectURL(url), 60000)
    } catch (err) {
      setError(err.message || t("The prescription could not be opened."))
    }
  }

  const formatDate = (dateStr) => {
    if (!dateStr) return "—"
    return new Date(dateStr).toLocaleDateString("en-GB", { day: "2-digit", month: "short", year: "numeric" })
  }

  const filteredPrescriptions = prescriptions.filter(FILTERS[filter] || FILTERS.all)

  return (
    <div className="space-y-6">
      <PageHeader
        className="mb-0!"
        title={t("Prescriptions")}
        description={t("Medicines your doctors have prescribed.")}
        actions={
          <SegmentedControl
            label="Filter prescriptions"
            value={filter}
            onChange={setFilter}
            options={[
              { value: "all", label: "All" },
              { value: "current", label: "Current" },
              { value: "dispensed", label: "Dispensed" },
              { value: "cancelled", label: "Cancelled" },
            ]}
          />
        }
      />

      {error && <Alert tone="danger">{error}</Alert>}

      {loading ? (
        <Card><SkeletonRows rows={3} /></Card>
      ) : filteredPrescriptions.length === 0 ? (
        <Card>
          <EmptyState
            icon={Pill}
            title={prescriptions.length ? t("No prescriptions match this filter") : t("No prescriptions yet")}
            description={prescriptions.length ? undefined : t("Prescriptions from your visits will appear here.")}
          />
        </Card>
      ) : (
        <ul className="space-y-4">
          {filteredPrescriptions.map((rx) => (
            <li key={rx.id}>
              <Card className="overflow-hidden">
                <div className="flex flex-wrap items-start justify-between gap-3 px-5 py-4">
                  <div>
                    <p className="font-semibold text-ink-900">
                      {rx.doctor_name ? `Dr. ${rx.doctor_name.replace(/^Dr\.?\s*/i, "")}` : t("Prescription")}
                    </p>
                    <p className="text-[13px] text-ink-500">
                      {formatDate(rx.created_at)}
                      {rx.hospital_name ? ` · ${rx.hospital_name}` : ""}
                      {rx.dispensed_at ? ` · dispensed ${formatDate(rx.dispensed_at)}` : ""}
                    </p>
                  </div>
                  <StatusBadge status={rx.status} />
                </div>
                {(rx.items || []).length > 0 ? (
                  <TableWrap className="border-t border-line">
                    <table className="hms-table">
                      <thead>
                        <tr>
                          <th scope="col">{t("Medicine")}</th>
                          <th scope="col">{t("Dose")}</th>
                          <th scope="col">{t("How often")}</th>
                          <th scope="col">{t("For")}</th>
                          <th scope="col" className="num">{t("Qty")}</th>
                        </tr>
                      </thead>
                      <tbody>
                        {rx.items.map((item, i) => (
                          <tr key={item.id || i}>
                            <td>
                              <span className="block font-medium text-ink-900">{item.name}</span>
                              {item.instructions && <span className="block text-xs text-ink-500">{item.instructions}</span>}
                            </td>
                            <td>{item.dosage || "—"}</td>
                            <td className="tabular-nums">{item.frequency || "—"}</td>
                            <td>{item.duration || "—"}</td>
                            <td className="num">{item.quantity ?? "—"}</td>
                          </tr>
                        ))}
                      </tbody>
                    </table>
                  </TableWrap>
                ) : (
                  <p className="border-t border-line px-5 py-3 text-sm text-ink-500">{t("No medicines listed.")}</p>
                )}
              </Card>
            </li>
          ))}
        </ul>
      )}

      <section aria-labelledby="handwritten-rx-heading" className="space-y-3">
        <h2 id="handwritten-rx-heading" className="text-lg font-semibold text-ink-900">{t("Handwritten prescriptions")}</h2>
        {handwrittenError ? (
          <Alert tone="warning">{t("Handwritten prescriptions could not be loaded.")}</Alert>
        ) : handwritten === null ? (
          <Card><SkeletonRows rows={2} /></Card>
        ) : handwritten.length === 0 ? (
          <Card><EmptyState icon={Pill} title={t("No handwritten prescriptions yet")} /></Card>
        ) : (
          <ul className="space-y-3">
            {handwritten.map((rx) => (
              <li key={rx.id}>
                <Card className="flex flex-wrap items-center justify-between gap-3 px-5 py-4">
                  <div>
                    <p className="font-semibold text-ink-900">
                      {rx.doctor ? `Dr. ${rx.doctor.replace(/^Dr\.?\s*/i, "")}` : t("Prescription")}
                    </p>
                    <p className="text-[13px] text-ink-500">{formatDate(rx.finalized_at || rx.created_at)}</p>
                  </div>
                  <div className="flex items-center gap-3">
                    <StatusBadge status={rx.status} />
                    <button
                      type="button"
                      onClick={() => openHandwrittenPdf(rx.id)}
                      className="rounded-lg bg-blue-50 px-3 py-2 text-sm text-blue-700"
                    >
                      {t("View PDF")}
                    </button>
                  </div>
                </Card>
              </li>
            ))}
          </ul>
        )}
      </section>
    </div>
  )
}

export default PatientPrescriptions
