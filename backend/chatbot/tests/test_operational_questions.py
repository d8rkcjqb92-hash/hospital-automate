"""
Operational questions that staff ask in everyday words (defects D-02, D-03, D-04
of the end-to-end test): who is waiting, which lab requests are open, blood
requests and stock, the latest vitals, and a follow-up that names nothing.

Each answer is still read through the portal's own viewsets, so a role the
portal refuses is refused here too.
"""
import datetime

from django.test import TestCase

from appointments.models import Appointment
from bloodbank.models import BloodInventory, BloodRequest
from chatbot.services.intent_service import Intent, classify
from chatbot.tests.helpers import ask, make_hospital, make_patient, make_staff, reply_of
from clinical.models import VitalSign
from config.hospital_time import hospital_today
from doctors.models import Doctor
from encounters.models import QueueToken, Visit
from laboratory.models import LabTest
from nurses.models import Nurse, NursingAssessment, PatientAssignment


class OperationalIntentTests(TestCase):
    """The words staff really use must reach a worklist, not the generic answer."""

    def assertIntent(self, message, intent):
        self.assertEqual(classify(message).intent, intent, message)

    def test_waiting_patients_is_the_queue(self):
        self.assertIntent("Which patients are waiting?", Intent.QUEUE_STATUS)
        self.assertIntent("Which patients are waiting for consultation?", Intent.QUEUE_STATUS)

    def test_pending_lab_requests_are_lab_work(self):
        self.assertIntent("Which test requests are pending?", Intent.LAB_RESULTS)
        self.assertIntent("Which reports require verification?", Intent.LAB_RESULTS)
        self.assertIntent("Which laboratory requests have I created?", Intent.LAB_RESULTS)

    def test_blood_questions_have_their_own_intents(self):
        self.assertIntent("Which blood requests are pending?", Intent.BLOOD_REQUESTS)
        self.assertIntent("Which blood groups have available inventory?", Intent.BLOOD_INVENTORY)
        self.assertIntent("Show blood bank stock", Intent.BLOOD_INVENTORY)

    def test_latest_vitals_is_vitals(self):
        self.assertIntent("What are the latest recorded vitals?", Intent.VITALS)

    def test_a_medical_question_is_still_a_medical_question(self):
        self.assertIntent("Should I take paracetamol for blood pressure?", Intent.MEDICAL_ADVICE)


class OperationalAnswerTests(TestCase):
    def setUp(self):
        self.hospital = make_hospital("Hospital A")
        self.other = make_hospital("Hospital B")
        _, self.patient = make_patient(self.hospital, "Asha Verma", uhid="TST-2026-000020")
        self.doctor_user = make_staff(self.hospital, "Doctor")
        self.doctor = Doctor.objects.create(hospital=self.hospital, user=self.doctor_user, name="Dr Meera Nair")
        self.receptionist = make_staff(self.hospital, "Receptionist")
        self.lab = make_staff(self.hospital, "Lab Staff")
        self.bloodbank = make_staff(self.hospital, "Blood Bank Staff")
        self.nurse_user = make_staff(self.hospital, "Nurse")
        nurse = Nurse.objects.create(hospital=self.hospital, user=self.nurse_user, name="Nurse Joy", phone="9000000000")
        PatientAssignment.objects.create(
            nurse=nurse, patient=self.patient, hospital=self.hospital, shift="Day", shift_date=hospital_today(),
        )

    def lab_test(self, status="Ordered", hospital=None, patient=None):
        return LabTest.objects.create(
            hospital=hospital or self.hospital, patient=patient or self.patient, doctor=self.doctor,
            name="Complete Blood Count", status=status, test_date=hospital_today(),
        )

    # --- D-02 ---------------------------------------------------------------

    def test_the_front_desk_sees_who_is_waiting(self):
        visit = Visit.objects.create(hospital=self.hospital, patient=self.patient, doctor=self.doctor)
        QueueToken.objects.create(
            hospital=self.hospital, visit=visit, patient=self.patient, doctor=self.doctor,
            token_date=hospital_today(), token_number=3, status="Waiting",
        )
        reply = reply_of(self.receptionist, self.hospital, "Which patients are waiting?")
        self.assertIn("Asha Verma", reply)

    def test_the_lab_sees_pending_test_requests(self):
        self.lab_test()
        reply = reply_of(self.lab, self.hospital, "Which test requests are pending?")
        self.assertIn("Complete Blood Count", reply)

    def test_a_doctor_sees_the_lab_requests_of_patients_in_their_care(self):
        Visit.objects.create(hospital=self.hospital, patient=self.patient, doctor=self.doctor)
        self.lab_test()
        reply = reply_of(self.doctor_user, self.hospital, "Which laboratory requests have I created?")
        self.assertIn("Complete Blood Count", reply)

    def test_another_hospitals_lab_request_is_not_shown(self):
        _, stranger = make_patient(self.other, "Zed Stranger")
        self.lab_test(hospital=self.other, patient=stranger)
        reply = reply_of(self.lab, self.hospital, "Which test requests are pending?")
        self.assertNotIn("Zed Stranger", reply)

    def test_blood_bank_sees_pending_requests(self):
        BloodRequest.objects.create(
            hospital=self.hospital, patient=self.patient, blood_group="O+", component="Whole Blood", units=1,
            requested_by=self.doctor, indication="Surgery",
        )
        reply = reply_of(self.bloodbank, self.hospital, "Which blood requests are pending?")
        self.assertIn("O+", reply)
        self.assertIn("Asha Verma", reply)

    def test_blood_bank_sees_stock(self):
        BloodInventory.objects.create(hospital=self.hospital, blood_group="B-", component="Whole Blood", units=4)
        BloodInventory.objects.create(hospital=self.other, blood_group="AB-", component="Whole Blood", units=9)
        reply = reply_of(self.bloodbank, self.hospital, "Which blood groups have available inventory?")
        self.assertIn("B-", reply)
        self.assertNotIn("AB-", reply)

    def test_a_receptionist_is_refused_blood_data(self):
        BloodInventory.objects.create(hospital=self.hospital, blood_group="B-", component="Whole Blood", units=4)
        reply = reply_of(self.receptionist, self.hospital, "Which blood groups have available inventory?")
        self.assertNotIn("B-", reply)

    def test_a_patient_gets_no_blood_stock(self):
        BloodInventory.objects.create(hospital=self.hospital, blood_group="B-", component="Whole Blood", units=4)
        user, _ = make_patient(self.hospital, "Plain Patient")
        reply = reply_of(user, self.hospital, "Which blood groups have available inventory?")
        self.assertNotIn("B-", reply)

    def test_an_empty_blood_stock_says_so(self):
        reply = reply_of(self.bloodbank, self.hospital, "Which blood groups have available inventory?")
        self.assertIn("no blood", reply.lower())

    # --- D-04 ---------------------------------------------------------------

    def test_a_nurse_sees_the_latest_vitals_of_assigned_patients_without_a_uhid(self):
        visit = Visit.objects.create(hospital=self.hospital, patient=self.patient, doctor=self.doctor)
        VitalSign.objects.create(visit=visit, systolic_bp=118, diastolic_bp=76, heart_rate=92, temperature=100.4)
        reply = reply_of(self.nurse_user, self.hospital, "What are the latest recorded vitals?")
        self.assertIn("Asha Verma", reply)
        self.assertIn("118/76", reply)
        self.assertNotIn("UHID", reply)

    def test_vitals_of_an_unassigned_patient_are_not_listed_to_a_nurse(self):
        _, unassigned = make_patient(self.hospital, "Not Assigned")
        visit = Visit.objects.create(hospital=self.hospital, patient=unassigned, doctor=self.doctor)
        VitalSign.objects.create(visit=visit, systolic_bp=141, diastolic_bp=91)
        reply = reply_of(self.nurse_user, self.hospital, "What are the latest recorded vitals?")
        self.assertNotIn("141/91", reply)
        self.assertNotIn("Not Assigned", reply)

    def test_a_nurse_also_sees_the_ward_vitals_with_the_temperature_unit(self):
        # The nurse records ward vitals in the nursing record, not as a visit reading.
        NursingAssessment.objects.create(
            patient=self.patient, hospital=self.hospital, nurse=Nurse.objects.get(user=self.nurse_user),
            assessment_type="Focused",
            vitals={"bp": "110/70", "pulse": "88", "temperature": "100.4", "temperature_unit": "F"},
        )
        reply = reply_of(self.nurse_user, self.hospital, "What are the latest recorded vitals?")
        self.assertIn("Asha Verma", reply)
        self.assertIn("110/70", reply)
        self.assertIn("100.4 °F", reply)

    def test_ward_vitals_of_an_unassigned_patient_are_not_listed(self):
        _, unassigned = make_patient(self.hospital, "Not Assigned")
        NursingAssessment.objects.create(
            patient=unassigned, hospital=self.hospital, assessment_type="Focused",
            vitals={"bp": "141/91", "pulse": "99"},
        )
        reply = reply_of(self.nurse_user, self.hospital, "What are the latest recorded vitals?")
        self.assertNotIn("141/91", reply)

    def test_a_receptionist_is_refused_ward_vitals(self):
        NursingAssessment.objects.create(
            patient=self.patient, hospital=self.hospital, assessment_type="Focused", vitals={"bp": "110/70"},
        )
        reply = reply_of(self.receptionist, self.hospital, "What are the latest recorded vitals?")
        self.assertNotIn("110/70", reply)

    # --- lab tests the doctor already has results for -----------------------

    def test_requests_i_created_include_the_finished_ones(self):
        Visit.objects.create(hospital=self.hospital, patient=self.patient, doctor=self.doctor)
        self.lab_test(status="Released")
        reply = reply_of(self.doctor_user, self.hospital, "Which laboratory requests have I created?")
        self.assertIn("Complete Blood Count", reply)

    def test_pending_requests_still_leave_out_the_finished_ones(self):
        self.lab_test(status="Released")
        reply = reply_of(self.lab, self.hospital, "Which test requests are pending?")
        self.assertNotIn("Complete Blood Count", reply)

    def test_a_receptionist_is_still_refused_vitals(self):
        visit = Visit.objects.create(hospital=self.hospital, patient=self.patient, doctor=self.doctor)
        VitalSign.objects.create(visit=visit, systolic_bp=118, diastolic_bp=76)
        reply = reply_of(self.receptionist, self.hospital, "What are the latest recorded vitals?")
        self.assertNotIn("118/76", reply)


class FollowUpTests(TestCase):
    """D-03: a short follow-up keeps the topic of the question before it, and nothing more."""

    def setUp(self):
        self.hospital = make_hospital("Hospital A")
        self.user, self.patient = make_patient(self.hospital, "Follow Patient")
        self.doctor = Doctor.objects.create(hospital=self.hospital, name="Dr Asha Rao", specialization="Cardiology")
        Appointment.objects.create(
            patient=self.patient, hospital=self.hospital, doctor=self.doctor, status="Scheduled",
            appointment_date=hospital_today() + datetime.timedelta(days=3), appointment_time="10:00",
        )

    def say(self, message, conversation_id=None):
        response = ask(self.user, self.hospital, message, conversation_id=conversation_id)
        self.assertEqual(response.status_code, 200, response.content)
        return response.json()

    def test_which_doctor_is_that_with_answers_from_the_appointment(self):
        first = self.say("What are my upcoming appointments?")
        second = self.say("And which doctor is that with?", first["conversation_id"])
        self.assertIn("Asha Rao", second["reply"])

    def test_the_same_words_in_a_new_conversation_do_not_borrow_a_topic(self):
        self.say("What are my upcoming appointments?")
        second = self.say("And which doctor is that with?")
        self.assertNotIn("10:00", second["reply"])

    def test_a_follow_up_after_a_greeting_is_not_a_records_question(self):
        first = self.say("Hello")
        second = self.say("And which doctor is that with?", first["conversation_id"])
        self.assertNotIn("10:00", second["reply"])

    def test_a_follow_up_never_overrides_a_clear_new_question(self):
        first = self.say("What are my upcoming appointments?")
        second = self.say("Should I stop taking my medicine?", first["conversation_id"])
        self.assertNotIn("10:00", second["reply"])
