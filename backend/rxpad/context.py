"""The paper's header, read from the HMS database. Nothing here is invented: a missing value is left out."""

from clinical.models import VitalSign
from patients.models import PatientHospital


def _clean(parts):
    return [str(part).strip() for part in parts if part and str(part).strip()]


def vitals_line(visit):
    vital = VitalSign.objects.filter(visit=visit).order_by("-recorded_at").first()
    if vital is None:
        return ""
    parts = []
    if vital.systolic_bp is not None and vital.diastolic_bp is not None:
        parts.append(f"BP {vital.systolic_bp}/{vital.diastolic_bp} mmHg")
    if vital.heart_rate is not None:
        parts.append(f"Pulse {vital.heart_rate}/min")
    if vital.temperature is not None:
        parts.append(f"Temp {vital.temperature:g} C")
    if vital.spo2 is not None:
        parts.append(f"SpO2 {vital.spo2}%")
    if vital.weight is not None:
        parts.append(f"Wt {vital.weight:g} kg")
    if vital.height is not None:
        parts.append(f"Ht {vital.height:g} cm")
    return "Vitals: " + ", ".join(parts) if parts else ""


def paper_context(prescription):
    hospital, doctor, patient, visit = (prescription.hospital, prescription.doctor,
                                         prescription.patient, prescription.visit)
    registration = _clean([doctor.registration_number])
    council = doctor.registration_council
    return {
        "hospital": {
            "name": hospital.name,
            "lines": _clean([
                hospital.address,
                ", ".join(_clean([hospital.city, hospital.state])),
                f"Phone: {hospital.phone}" if hospital.phone else "",
                hospital.email,
            ]),
        },
        "doctor": {
            "name": doctor.name,
            "qualification": doctor.qualification,
            "specialization": doctor.specialization,
            "department": doctor.department.name if doctor.department_id else "",
            "registration_number": doctor.registration_number,
            "registration_council": council,
            "lines": _clean([
                doctor.qualification,
                doctor.specialization,
                f"Dept: {doctor.department.name}" if doctor.department_id else "",
                f"Reg. No. {registration[0]}{f' ({council})' if council else ''}" if registration else "",
            ]),
        },
        "patient": {
            "name": patient.name,
            "uhid": (PatientHospital.objects.filter(patient=patient, hospital=hospital)
                     .values_list("uhid", flat=True).first() or ""),
            "age": patient.age,
            "gender": patient.gender,
        },
        "visit": {
            "id": visit.id,
            "date": visit.visit_date.isoformat(),
            "type": visit.visit_type,
        },
        "vitals": vitals_line(visit),
    }
