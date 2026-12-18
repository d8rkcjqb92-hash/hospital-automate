import { useCallback, useEffect, useState } from "react"
import { Check, Droplet, Hospital, PackageCheck, Pencil, Plus, RefreshCw, Trash2, X } from "lucide-react"
import { usePatient } from "../assets/context/PatientContext.jsx"
import { useRole } from "../assets/context/RoleContext.jsx"
import api from "../services/api"
import { useLinkedPatient } from "../utils/linkedPatient.js"
import { useToast } from "../components/Toast.jsx"
import PatientPicker from "../components/patients/PatientPicker.jsx"
import {
  Alert,
  Button,
  Card,
  CardHeader,
  EmptyState,
  Field,
  Input,
  Modal,
  PageHeader,
  Select,
  SkeletonRows,
  StatusBadge,
  TableWrap,
  useConfirm,
} from "../components/ui"
import { useLanguage } from "../assets/context/LanguageContext.jsx"

const BLOOD_GROUPS = ["A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"]
const COMPONENTS = ["Whole Blood", "Packed Red Cells", "Platelets", "Fresh Frozen Plasma", "Cryoprecipitate"]
const EMPTY_REQUEST = { patient: "", blood_group: "", component: "Whole Blood", units: 1, indication: "" }
const EMPTY_CROSSMATCH = { recipient_blood_group: "", result: "Compatible", notes: "" }
const EMPTY_RECEIVE = { blood_group: "", component: "Whole Blood", units: 1, expiry_date: "", remarks: "", screening_status: "", screening_notes: "" }
const list = (data) => (Array.isArray(data) ? data : data?.results || [])

const daysUntil = (date) => (date ? Math.ceil((new Date(date) - new Date()) / 86400000) : null)

function BloodBank() {
  const { t } = useLanguage()
  const toast = useToast()
  const [confirm, confirmDialog] = useConfirm()
  const { selectedHospital } = usePatient()
  const { activeRoleName } = useRole()
  const canCrossmatch = activeRoleName === "Blood Bank Staff"
  const [crossmatchFor, setCrossmatchFor] = useState(null)
  const [crossmatchForm, setCrossmatchForm] = useState(EMPTY_CROSSMATCH)
  const [crossmatchSaving, setCrossmatchSaving] = useState(false)

  const [inventory, setInventory] = useState([])
  const [requests, setRequests] = useState([])
  const [loading, setLoading] = useState(false)
  const [loadError, setLoadError] = useState("")
  const [editingRequest, setEditingRequest] = useState(null)
  // Opened from the ER action menu with ?patient=<id>: start a request for them.
  const linked = useLinkedPatient()
  const [showRequestModal, setShowRequestModal] = useState(Boolean(linked.patientId))
  const [requestForm, setRequestForm] = useState(linked.patientId ? { ...EMPTY_REQUEST, patient: linked.patientId } : EMPTY_REQUEST)
  const [saving, setSaving] = useState(false)
  const [busy, setBusy] = useState("")
  const [showReceiveModal, setShowReceiveModal] = useState(false)
  const [receiveForm, setReceiveForm] = useState(EMPTY_RECEIVE)
  const [receiveSaving, setReceiveSaving] = useState(false)

  const fetchData = useCallback(async () => {
    if (!selectedHospital) {
      setInventory([])
      setRequests([])
      setLoading(false)
      return
    }
    setLoading(true)
    setLoadError("")
    try {
      const [invRes, reqRes] = await Promise.all([
        api.bloodbank.inventory.list(selectedHospital.id),
        api.bloodbank.requests.list(selectedHospital.id),
      ])
      setInventory(list(invRes))
      setRequests(list(reqRes))
    } catch (err) {
      setLoadError(err.message || "Failed to load blood bank data")
    } finally {
      setLoading(false)
    }
  }, [selectedHospital])

  useEffect(() => {
    fetchData()
  }, [fetchData])

  const resetForms = () => {
    setEditingRequest(null)
    setRequestForm(EMPTY_REQUEST)
    setShowRequestModal(false)
  }

  const handleRequestSubmit = async (e) => {
    e.preventDefault()
    if (!selectedHospital) return
    setSaving(true)
    const payload = {
      hospital: selectedHospital.id,
      patient: requestForm.patient ? Number(requestForm.patient) : null,
      blood_group: requestForm.blood_group,
      component: requestForm.component,
      units: Number(requestForm.units),
      indication: requestForm.indication.trim(),
    }
    try {
      if (editingRequest) await api.bloodbank.requests.patch(editingRequest.id, payload)
      else await api.bloodbank.requests.create(payload)
      toast.success(editingRequest ? "Blood request updated" : "Blood request created")
      resetForms()
      fetchData()
    } catch (err) {
      toast.error(err.message || "The request was not saved")
    } finally {
      setSaving(false)
    }
  }

  const handleEdit = (req) => {
    setEditingRequest(req)
    setRequestForm({
      patient: req.patient ? String(req.patient) : "",
      blood_group: req.blood_group || "",
      component: req.component || "Whole Blood",
      units: req.units || 1,
      indication: req.indication || "",
    })
    setShowRequestModal(true)
  }

  const handleReceiveSubmit = async (e) => {
    e.preventDefault()
    if (!selectedHospital) return
    setReceiveSaving(true)
    const payload = {
      hospital: selectedHospital.id,
      blood_group: receiveForm.blood_group,
      component: receiveForm.component,
      units: Number(receiveForm.units),
      ...(receiveForm.expiry_date && { expiry_date: receiveForm.expiry_date }),
      ...(receiveForm.remarks && { remarks: receiveForm.remarks }),
      screening_status: receiveForm.screening_status,
      ...(receiveForm.screening_notes && { screening_notes: receiveForm.screening_notes }),
    }
    try {
      await api.bloodbank.transactions.receive(payload)
      toast.success(t("Blood received and inventory updated"))
      setShowReceiveModal(false)
      setReceiveForm(EMPTY_RECEIVE)
      fetchData()
    } catch (err) {
      toast.error(err.message || t("Failed to record blood receipt"))
    } finally {
      setReceiveSaving(false)
    }
  }

  const handleDelete = async (req) => {
    if (!(await confirm({ title: "Delete blood request?", message: t("Delete the request for {patient}? This cannot be undone.", { patient: req.patient_name || "this patient" }), confirmLabel: "Delete" }))) return
    try {
      await api.bloodbank.requests.delete(req.id)
      toast.success("Blood request deleted")
      fetchData()
    } catch (err) {
      toast.error(err.message || "The request was not deleted")
    }
  }

  const handleCrossmatchSubmit = async (e) => {
    e.preventDefault()
    if (!crossmatchFor) return
    setCrossmatchSaving(true)
    try {
      await api.bloodbank.requests.crossmatch(crossmatchFor.id, crossmatchForm)
      toast.success(t("Cross-match recorded"))
      setCrossmatchFor(null)
      setCrossmatchForm(EMPTY_CROSSMATCH)
      fetchData()
    } catch (err) {
      toast.error(err.message || t("The cross-match was not saved"))
    } finally {
      setCrossmatchSaving(false)
    }
  }

  const runAction = async (req, action) => {
    const copy = {
      approve: { title: "Approve request?", message: t("Approve {units} unit(s) of {bloodGroup} {component} for {patient}? Stock is checked but not yet deducted.", { units: req.units, bloodGroup: req.blood_group, component: req.component, patient: req.patient_name }), label: "Approve", done: "Request approved" },
      issue: { title: "Issue blood?", message: t("Issue {units} unit(s) of {bloodGroup} {component} to {patient}? This deducts the units from stock.", { units: req.units, bloodGroup: req.blood_group, component: req.component, patient: req.patient_name }), label: "Issue", done: "Blood issued and stock updated" },
      reject: { title: "Reject request?", message: t("Reject the request for {patient}?", { patient: req.patient_name }), label: "Reject", done: "Request rejected" },
    }[action]
    if (!(await confirm({ title: copy.title, message: copy.message, confirmLabel: copy.label, destructive: action === "reject" }))) return
    setBusy(`${action}-${req.id}`)
    try {
      await api.bloodbank.requests[action](req.id)
      toast.success(copy.done)
      fetchData()
    } catch (err) {
      toast.error(err.message || t("Could not {action} the request", { action }))
    } finally {
      setBusy("")
    }
  }

  const header = (
    <PageHeader
      title={t("Blood bank")}
      description={selectedHospital ? t("Stock and requests at {hospital}.", { hospital: selectedHospital.name }) : undefined}
      breadcrumbs={[{ label: "Home", to: "/" }, { label: "Blood bank" }]}
      actions={
        selectedHospital && (
          <>
            <Button variant="secondary" icon={RefreshCw} onClick={fetchData} disabled={loading}>{t("Refresh")}</Button>
            <Button variant="secondary" icon={PackageCheck} onClick={() => { setReceiveForm(EMPTY_RECEIVE); setShowReceiveModal(true) }}>{t("Receive blood")}</Button>
            <Button icon={Plus} onClick={() => { resetForms(); setShowRequestModal(true) }}>{t("New request")}</Button>
          </>
        )
      }
    />
  )

  if (!selectedHospital) {
    return (
      <>{confirmDialog}<div className="space-y-5">
        {header}
        <Card><EmptyState icon={Hospital} title={t("Select a hospital")} description="Choose a hospital in the header to view its blood bank." /></Card>
      </div></>
    )
  }

  // Units by blood group across components, for the stock overview.
  const byGroup = BLOOD_GROUPS.map((group) => {
    const rows = inventory.filter((i) => i.blood_group === group)
    return {
      group,
      units: rows.reduce((s, r) => s + Number(r.units || 0), 0),
      expiringSoon: rows.some((r) => {
        const d = daysUntil(r.expiry_date)
        return d !== null && d >= 0 && d <= 7 && Number(r.units) > 0
      }),
    }
  })
  const openRequests = requests.filter((r) => r.status === "Requested" || r.status === "Approved")

  return (
    <>{confirmDialog}<div className="space-y-5">
      {header}

      {loadError && (
        <Alert tone="danger" action={<Button size="sm" variant="secondary" onClick={fetchData}>{t("Retry")}</Button>}>{loadError}</Alert>
      )}

      <Card>
        <CardHeader title={t("Stock by blood group")} description="All components, in units. Groups with stock expiring within 7 days are flagged." />
        {loading && inventory.length === 0 ? (
          <SkeletonRows rows={2} />
        ) : (
          <ul className="grid grid-cols-2 gap-px bg-line sm:grid-cols-4 xl:grid-cols-8">
            {byGroup.map(({ group, units, expiringSoon }) => (
              <li key={group} className="bg-white px-4 py-4">
                <p className="flex items-center gap-1.5 text-sm font-semibold text-ink-700">
                  <Droplet size={15} className="text-red-500" aria-hidden="true" /> {group}
                </p>
                <p className={`mt-1 text-2xl font-semibold tabular-nums ${units === 0 ? "text-red-700" : "text-ink-900"}`}>{units}</p>
                <p className={`text-xs ${expiringSoon ? "font-medium text-amber-700" : units === 0 ? "text-red-700" : "text-ink-500"}`}>
                  {expiringSoon ? t("Expiring soon") : units === 0 ? t("None in stock") : t("units")}
                </p>
              </li>
            ))}
          </ul>
        )}
      </Card>

      <div className="grid grid-cols-1 gap-5 2xl:grid-cols-[minmax(0,1fr)_28rem]">
        <Card className="overflow-hidden">
          <CardHeader title={t("Requests")} description={t("{count} open", { count: openRequests.length })} />
          {loading && requests.length === 0 ? (
            <SkeletonRows rows={4} />
          ) : requests.length === 0 ? (
            <EmptyState icon={Droplet} title={t("No blood requests yet")} />
          ) : (
            <TableWrap>
              <table className="hms-table">
                <thead>
                  <tr>
                    <th scope="col">{t("Patient")}</th>
                    <th scope="col">{t("Group")}</th>
                    <th scope="col">{t("Component")}</th>
                    <th scope="col" className="num">{t("Units")}</th>
                    <th scope="col">{t("Cross-match")}</th>
                    <th scope="col">{t("Status")}</th>
                    <th scope="col"><span className="sr-only">{t("Actions")}</span></th>
                  </tr>
                </thead>
                <tbody>
                  {requests.map((req) => (
                    <tr key={req.id}>
                      <td>
                        <span className="block font-medium text-ink-900">{req.patient_name || `Patient #${req.patient}`}</span>
                        <span className="block text-xs text-ink-500 tabular-nums">{req.created_at ? new Date(req.created_at).toLocaleString("en-IN", { dateStyle: "medium", timeStyle: "short" }) : ""}</span>
                      </td>
                      <td className="font-semibold text-ink-900">{req.blood_group}</td>
                      <td className="text-ink-600">{req.component}</td>
                      <td className="num">{req.units}</td>
                      <td className="text-ink-600" title={req.indication || ""}>
                        {req.crossmatch_result ? `${req.crossmatch_result} (${req.recipient_blood_group})` : t("Not done")}
                      </td>
                      <td><StatusBadge status={req.status} /></td>
                      <td>
                        <div className="flex items-center justify-end gap-1">
                          {canCrossmatch && ["Requested", "Approved"].includes(req.status) && (
                            <Button size="sm" variant="secondary" onClick={() => { setCrossmatchFor(req); setCrossmatchForm(EMPTY_CROSSMATCH) }}>{t("Cross-match")}</Button>
                          )}
                          {req.status === "Requested" && (
                            <>
                              <Button size="sm" variant="subtle" icon={Check} loading={busy === `approve-${req.id}`} onClick={() => runAction(req, "approve")}>{t("Approve")}</Button>
                              <Button size="icon-sm" variant="ghost" icon={X} onClick={() => runAction(req, "reject")} aria-label={t("Reject request")} title={t("Reject")} />
                              <Button size="icon-sm" variant="ghost" icon={Pencil} onClick={() => handleEdit(req)} aria-label={t("Edit request")} title={t("Edit")} />
                            </>
                          )}
                          {req.status === "Approved" && (
                            <Button size="sm" icon={PackageCheck} loading={busy === `issue-${req.id}`} disabled={req.crossmatch_result !== "Compatible"} title={req.crossmatch_result !== "Compatible" ? t("A compatible cross-match is required before issue") : undefined} onClick={() => runAction(req, "issue")}>{t("Issue")}</Button>
                          )}
                          {req.status === "Requested" && (
                            <Button size="icon-sm" variant="danger-ghost" icon={Trash2} onClick={() => handleDelete(req)} aria-label={t("Delete request")} title={t("Delete")} />
                          )}
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </TableWrap>
          )}
        </Card>

        <Card className="self-start overflow-hidden">
          <CardHeader title={t("Inventory lots")} />
          {inventory.length === 0 ? (
            <EmptyState compact icon={Droplet} title={t("No inventory recorded")} />
          ) : (
            <TableWrap>
              <table className="hms-table">
                <thead>
                  <tr>
                    <th scope="col">{t("Group")}</th>
                    <th scope="col">{t("Component")}</th>
                    <th scope="col" className="num">{t("Units")}</th>
                    <th scope="col">{t("Expiry")}</th>
                  </tr>
                </thead>
                <tbody>
                  {inventory.map((item) => {
                    const d = daysUntil(item.expiry_date)
                    return (
                      <tr key={item.id}>
                        <td className="font-semibold text-ink-900">{item.blood_group}</td>
                        <td className="text-ink-600">{item.component}</td>
                        <td className="num">{item.units}</td>
                        <td className={`whitespace-nowrap tabular-nums ${d !== null && d < 0 ? "font-medium text-red-700" : d !== null && d <= 7 ? "font-medium text-amber-700" : "text-ink-600"}`}>
                          {item.expiry_date ? new Date(item.expiry_date).toLocaleDateString("en-IN") : "—"}
                          {d !== null && d < 0 && t(" (expired)")}
                        </td>
                      </tr>
                    )
                  })}
                </tbody>
              </table>
            </TableWrap>
          )}
        </Card>
      </div>

      <Modal
        open={showRequestModal}
        onClose={resetForms}
        title={editingRequest ? t("Edit blood request") : t("New blood request")}
        footer={
          <>
            <Button variant="secondary" onClick={resetForms}>{t("Cancel")}</Button>
            <Button type="submit" form="blood-form" loading={saving}>{editingRequest ? t("Save changes") : t("Create request")}</Button>
          </>
        }
      >
        <form id="blood-form" onSubmit={handleRequestSubmit} className="space-y-4">
          <Field label="Patient">
            <PatientPicker hospitalId={selectedHospital?.id} value={requestForm.patient}
              selected={editingRequest ? { id: editingRequest.patient, name: editingRequest.patient_name } : null}
              onChange={(id) => setRequestForm((form) => ({ ...form, patient: id }))} />
          </Field>
          <div className="grid grid-cols-2 gap-4">
            <Field label="Blood group" required>
              <Select value={requestForm.blood_group} onChange={(e) => setRequestForm({ ...requestForm, blood_group: e.target.value })}>
                <option value="">{t("Select")}</option>
                {BLOOD_GROUPS.map((g) => <option value={g} key={g}>{t(g)}</option>)}
              </Select>
            </Field>
            <Field label="Units" required>
              <Input type="number" min="1" inputMode="numeric" value={requestForm.units} onChange={(e) => setRequestForm({ ...requestForm, units: e.target.value })} />
            </Field>
          </div>
          <Field label="Clinical indication" required>
            <Input value={requestForm.indication} required maxLength={500} onChange={(e) => setRequestForm({ ...requestForm, indication: e.target.value })} placeholder={t("e.g. post-operative anaemia, Hb 6.1 g/dL")} />
          </Field>
          <Field label="Component" required>
            <Select value={requestForm.component} onChange={(e) => setRequestForm({ ...requestForm, component: e.target.value })}>
              {COMPONENTS.map((c) => <option value={c} key={c}>{t(c)}</option>)}
              {requestForm.component && !COMPONENTS.includes(requestForm.component) && <option>{requestForm.component}</option>}
            </Select>
          </Field>
        </form>
      </Modal>

      <Modal
        open={showReceiveModal}
        onClose={() => setShowReceiveModal(false)}
        title={t("Receive blood into inventory")}
        footer={
          <>
            <Button variant="secondary" onClick={() => setShowReceiveModal(false)}>{t("Cancel")}</Button>
            <Button type="submit" form="receive-form" loading={receiveSaving}>{t("Record receipt")}</Button>
          </>
        }
      >
        <form id="receive-form" onSubmit={handleReceiveSubmit} className="space-y-4">
          <div className="grid grid-cols-2 gap-4">
            <Field label="Blood group" required>
              <Select value={receiveForm.blood_group} onChange={(e) => setReceiveForm({ ...receiveForm, blood_group: e.target.value })}>
                <option value="">{t("Select")}</option>
                {BLOOD_GROUPS.map((g) => <option value={g} key={g}>{t(g)}</option>)}
              </Select>
            </Field>
            <Field label="Units" required>
              <Input type="number" min="1" inputMode="numeric" value={receiveForm.units} onChange={(e) => setReceiveForm({ ...receiveForm, units: e.target.value })} />
            </Field>
          </div>
          <Field label="Component" required>
            <Select value={receiveForm.component} onChange={(e) => setReceiveForm({ ...receiveForm, component: e.target.value })}>
              {COMPONENTS.map((c) => <option value={c} key={c}>{t(c)}</option>)}
            </Select>
          </Field>
          <Field label="Infection screening" required>
            <Select value={receiveForm.screening_status} required onChange={(e) => setReceiveForm({ ...receiveForm, screening_status: e.target.value })}>
              <option value="">{t("Select")}</option>
              <option value="Passed">{t("Passed - all tests non-reactive")}</option>
              <option value="Pending">{t("Pending - do not stock yet")}</option>
              <option value="Failed">{t("Failed - do not stock")}</option>
            </Select>
          </Field>
          <Field label="Screening notes">
            <Input value={receiveForm.screening_notes} onChange={(e) => setReceiveForm({ ...receiveForm, screening_notes: e.target.value })} placeholder={t("HIV, HBV, HCV, syphilis, malaria results")} />
          </Field>
          <Field label="Expiry date">
            <Input type="date" value={receiveForm.expiry_date} onChange={(e) => setReceiveForm({ ...receiveForm, expiry_date: e.target.value })} />
          </Field>
          <Field label="Remarks">
            <Input value={receiveForm.remarks} onChange={(e) => setReceiveForm({ ...receiveForm, remarks: e.target.value })} placeholder={t("Donor ID, bag number, source…")} />
          </Field>
        </form>
      </Modal>

      <Modal
        open={Boolean(crossmatchFor)}
        onClose={() => setCrossmatchFor(null)}
        title={t("Record cross-match")}
        footer={
          <>
            <Button variant="secondary" onClick={() => setCrossmatchFor(null)}>{t("Cancel")}</Button>
            <Button type="submit" form="crossmatch-form" loading={crossmatchSaving}>{t("Save cross-match")}</Button>
          </>
        }
      >
        <form id="crossmatch-form" onSubmit={handleCrossmatchSubmit} className="space-y-4">
          {crossmatchFor && <p className="text-sm text-ink-600">{crossmatchFor.units} x {crossmatchFor.blood_group} {crossmatchFor.component} for {crossmatchFor.patient_name}</p>}
          <Field label="Recipient blood group (verified in the lab)" required>
            <Select value={crossmatchForm.recipient_blood_group} required onChange={(e) => setCrossmatchForm({ ...crossmatchForm, recipient_blood_group: e.target.value })}>
              <option value="">{t("Select")}</option>
              {BLOOD_GROUPS.map((g) => <option value={g} key={g}>{t(g)}</option>)}
            </Select>
          </Field>
          <Field label="Cross-match result" required>
            <Select value={crossmatchForm.result} onChange={(e) => setCrossmatchForm({ ...crossmatchForm, result: e.target.value })}>
              <option value="Compatible">{t("Compatible")}</option>
              <option value="Incompatible">{t("Incompatible")}</option>
            </Select>
          </Field>
          <Field label="Notes">
            <Input value={crossmatchForm.notes} onChange={(e) => setCrossmatchForm({ ...crossmatchForm, notes: e.target.value })} />
          </Field>
        </form>
      </Modal>
    </div></>
  )
}

export default BloodBank
