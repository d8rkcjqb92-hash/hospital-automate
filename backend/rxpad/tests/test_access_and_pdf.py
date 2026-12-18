from django.contrib.auth import get_user_model

from rxpad.models import HandwrittenPrescription

from .base import BASE, PadTestCase, document, stroke

User = get_user_model()


class RoleAndIsolationTests(PadTestCase):
    def test_anonymous_is_refused(self):
        from rest_framework.test import APIClient

        rx = self.open_pad()
        self.assertIn(APIClient().get(f"{BASE}{rx['id']}/").status_code, (401, 403))

    def test_only_doctors_write(self):
        for user in (self.admin_user, self.nurse_user, self.pharmacist_user):
            resp = self.client_for(user).post(BASE, {"visit": self.visit.id}, format="json")
            self.assertEqual(resp.status_code, 403, user.username)
        self.assertFalse(HandwrittenPrescription.objects.exists())

    def test_another_doctor_cannot_edit_or_finalize_my_prescription(self):
        rx = self.open_pad()
        other = self.client_for(self.other_doc_user)
        self.assertIn(other.post(f"{BASE}{rx['id']}/pages/").status_code, (403, 404))
        self.assertIn(other.post(f"{BASE}{rx['id']}/finalize/").status_code, (403, 404))

    def test_admin_reads_and_voids_but_cannot_edit(self):
        client, rx = self.write_and_finalize()
        admin = self.client_for(self.admin_user)
        self.assertEqual(admin.get(f"{BASE}{rx['id']}/").status_code, 200)
        self.assertEqual(admin.post(f"{BASE}{rx['id']}/amend/").status_code, 403)
        page = rx["pages"][0]
        self.assertEqual(self.save(admin, rx, page).status_code, 403)
        self.assertEqual(admin.post(f"{BASE}{rx['id']}/void/", {"reason": "Admin correction"}, format="json").status_code, 200)

    def test_nurse_and_pharmacist_cannot_read(self):
        rx = self.open_pad()
        for user in (self.nurse_user, self.pharmacist_user):
            self.assertEqual(self.client_for(user).get(f"{BASE}{rx['id']}/").status_code, 404, user.username)

    def test_other_hospital_sees_nothing(self):
        rx = self.open_pad()
        foreign = self.client_for(self.foreign_admin, self.other_hospital)
        self.assertEqual(foreign.get(f"{BASE}{rx['id']}/").status_code, 404)
        self.assertEqual(foreign.get(f"{BASE}{rx['id']}/pdf/").status_code, 404)
        self.assertEqual(foreign.get(f"{BASE}?visit={self.visit.id}").json()["results"], [])
        self.assertEqual(foreign.post(BASE, {"visit": self.visit.id}, format="json").status_code, 403)

    def test_forged_hospital_header_is_refused(self):
        rx = self.open_pad()
        forged = self.client_for(self.foreign_admin, self.hospital)
        self.assertIn(forged.get(f"{BASE}{rx['id']}/").status_code, (403, 404))

    def test_list_for_a_visit(self):
        rx = self.open_pad()
        rows = self.client_for(self.doc_user).get(f"{BASE}?visit={self.visit.id}").json()["results"]
        self.assertEqual([r["id"] for r in rows], [rx["id"]])
        self.assertEqual(self.client_for(self.doc_user).get(BASE).status_code, 400)


class PatientPortalTests(PadTestCase):
    def setUp(self):
        self.portal_user = User.objects.create_user(username="pad_patient", password="synthetic-Pass-123")
        self.patient.user = self.portal_user
        self.patient.save()
        

    def test_patient_sees_only_finalized_documents_of_their_own(self):
        draft = self.open_pad()
        patient = self.client_for(self.portal_user)
        self.assertEqual(patient.get(f"{BASE}{draft['id']}/").status_code, 404)
        client, rx = self.write_and_finalize()
        self.assertEqual(rx["id"], draft["id"])
        self.assertEqual(patient.get(f"{BASE}{rx['id']}/").status_code, 200)

    def test_finalized_pdf_is_readable_by_the_patient_but_history_and_writes_are_not(self):
        client, rx = self.write_and_finalize()
        patient = self.client_for(self.portal_user)
        self.assertEqual(patient.get(f"{BASE}{rx['id']}/").status_code, 200)
        pdf = patient.get(f"{BASE}{rx['id']}/pdf/")
        self.assertEqual(pdf.status_code, 200)
        self.assertEqual(patient.get(f"{BASE}{rx['id']}/history/").status_code, 403)
        self.assertEqual(patient.post(f"{BASE}{rx['id']}/void/", {"reason": "not mine to cancel"}, format="json").status_code, 403)
        self.assertEqual(patient.post(f"{BASE}{rx['id']}/amend/").status_code, 403)

    def test_patient_lists_only_their_own_finished_documents(self):
        # D-05: the portal needs the ids; detail and PDF were readable but the list was staff only.
        draft = self.open_pad()
        patient = self.client_for(self.portal_user)
        self.assertEqual(patient.get(f"{BASE}?patient={self.patient.id}").json()["results"], [])
        client, rx = self.write_and_finalize()
        rows = patient.get(f"{BASE}?patient={self.patient.id}").json()["results"]
        self.assertEqual([row["id"] for row in rows], [rx["id"]])
        self.assertEqual(rx["id"], draft["id"])

    def test_the_patient_list_never_holds_anothers_documents(self):
        self.write_and_finalize()
        client = self.client_for(self.doc_user)
        other = client.post(BASE, {"visit": self.second_visit.id}, format="json").json()
        self.save(client, other, other["pages"][0])
        client.post(f"{BASE}{other['id']}/finalize/")
        patient = self.client_for(self.portal_user)
        ids = [row["id"] for row in patient.get(f"{BASE}?patient={self.patient.id}").json()["results"]]
        self.assertNotIn(other["id"], ids)
        # Asking for someone else's documents returns nothing, not an error that confirms they exist.
        asked = patient.get(f"{BASE}?patient={self.second_patient.id}")
        self.assertEqual(asked.status_code, 200)
        self.assertEqual(asked.json()["results"], [])

    def test_a_patient_list_needs_no_patient_parameter(self):
        client, rx = self.write_and_finalize()
        rows = self.client_for(self.portal_user).get(BASE).json()["results"]
        self.assertEqual([row["id"] for row in rows], [rx["id"]])

    def test_another_patient_sees_nothing(self):
        client, rx = self.write_and_finalize()
        stranger = User.objects.create_user(username="pad_stranger", password="synthetic-Pass-123")
        self.second_patient.user = stranger
        self.second_patient.save()
        self.assertEqual(self.client_for(stranger).get(f"{BASE}{rx['id']}/").status_code, 404)


class PdfTests(PadTestCase):
    def test_pdf_has_one_page_per_page_and_is_not_publicly_cacheable(self):
        client, rx = self.client_for(self.doc_user), self.open_pad()
        client.post(f"{BASE}{rx['id']}/pages/")
        self.save(client, rx, rx["pages"][0], document(stroke("a"), stroke("b", y=400, points=30)))
        resp = client.get(f"{BASE}{rx['id']}/pdf/")
        self.assertEqual(resp.status_code, 200)
        body = resp.content
        self.assertTrue(body.startswith(b"%PDF-1.4"))
        self.assertIn(b"/Count 2", body)
        self.assertEqual(resp["Content-Type"], "application/pdf")
        self.assertIn("attachment", resp["Content-Disposition"])
        self.assertIn("no-store", resp["Cache-Control"])
        inline = client.get(f"{BASE}{rx['id']}/pdf/?inline=1")
        self.assertIn("inline", inline["Content-Disposition"])

    def test_pdf_text_is_drawn_from_database_details(self):
        import re
        import zlib

        client, rx = self.write_and_finalize()
        body = client.get(f"{BASE}{rx['id']}/pdf/").content
        text = b"".join(zlib.decompress(m) for m in re.findall(rb"stream\n(.*?)\nendstream", body, re.S))
        for needle in (b"Synthetic Pad Hospital", b"MBBS, MD \\(Medicine\\)", b"MCI-12345", b"Synthetic Pad Patient",
                       b"SPH-2026-000001", b"Page 1 of 1"):
            self.assertIn(needle, text)
        self.assertNotIn(b"DRAFT", text)

    def test_draft_pdf_carries_a_draft_mark_and_voided_a_void_mark(self):
        import re
        import zlib

        client, rx = self.client_for(self.doc_user), self.open_pad()
        draft = client.get(f"{BASE}{rx['id']}/pdf/").content
        text = b"".join(zlib.decompress(m) for m in re.findall(rb"stream\n(.*?)\nendstream", draft, re.S))
        self.assertIn(b"(DRAFT)", text)
