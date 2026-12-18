from clinical.models import Prescription
from audit.models import AuditLog
from rxpad.models import HandwrittenPrescription, PrescriptionPage, PrescriptionVersion

from security_tests.test_tenant_isolation import put_in_care

from .base import BASE, PadTestCase, document, stroke


class CreateAndSaveTests(PadTestCase):
    def test_open_pad_creates_one_draft_with_a_blank_first_page(self):
        rx = self.open_pad()
        self.assertEqual((rx["status"], rx["visit"], rx["patient"], rx["doctor_id"]),
                         ("Draft", self.visit.id, self.patient.id, self.doctor.id))
        self.assertEqual([p["page_number"] for p in rx["pages"]], [1])
        self.assertTrue(rx["is_editable"])
        self.assertFalse(rx["is_structured_order"])

    def test_opening_again_returns_the_same_document(self):
        first = self.open_pad()
        resp = self.client_for(self.doc_user).post(BASE, {"visit": self.visit.id}, format="json")
        self.assertEqual(resp.status_code, 200)
        self.assertEqual(resp.json()["id"], first["id"])
        self.assertEqual(HandwrittenPrescription.objects.count(), 1)

    def test_each_visit_has_its_own_document(self):
        one, two = self.open_pad(visit=self.visit), self.open_pad(visit=self.second_visit)
        self.assertNotEqual(one["id"], two["id"])
        self.assertEqual(two["patient"], self.second_patient.id)

    def test_paper_header_comes_from_the_database(self):
        paper = self.open_pad()["paper"]
        self.assertEqual(paper["hospital"]["name"], "Synthetic Pad Hospital")
        self.assertIn("12 Test Road", paper["hospital"]["lines"])
        self.assertEqual(paper["doctor"]["qualification"], "MBBS, MD (Medicine)")
        self.assertEqual(paper["doctor"]["registration_number"], "MCI-12345")
        self.assertEqual((paper["patient"]["uhid"], paper["patient"]["age"]), ("SPH-2026-000001", 41))
        self.assertEqual(paper["visit"]["id"], self.visit.id)

    def test_strokes_round_trip_exactly(self):
        client, rx = self.client_for(self.doc_user), self.open_pad()
        page = rx["pages"][0]
        doc = document(stroke("a"), stroke("b", tool="highlighter", color="#ffee00", width=14, opacity=0.35))
        saved = self.save(client, rx, page, doc)
        self.assertEqual(saved.status_code, 200, saved.content)
        self.assertEqual(saved.json()["revision"], 1)
        got = client.get(f"{BASE}{rx['id']}/pages/{page['page_id']}/").json()
        self.assertEqual(got["document"]["strokes"], doc["strokes"])
        self.assertEqual(got["stroke_count"], 2)

    def test_draft_can_be_updated_again(self):
        client, rx = self.client_for(self.doc_user), self.open_pad()
        page = rx["pages"][0]
        first = self.save(client, rx, page).json()
        second = self.save(client, rx, first, document(stroke("a"), stroke("c"))).json()
        self.assertEqual((second["revision"], second["stroke_count"]), (2, 2))
        self.assertEqual(client.get(f"{BASE}{rx['id']}/").json()["version"], 3)

    def test_old_ink_file_is_removed_after_a_newer_save(self):
        client, rx = self.client_for(self.doc_user), self.open_pad()
        first = self.save(client, rx, rx["pages"][0]).json()
        row = PrescriptionPage.objects.get(page_id=first["page_id"])
        old = row.stroke_file.name
        with self.captureOnCommitCallbacks(execute=True):
            self.save(client, rx, first, document(stroke("z")))
        self.assertFalse(row.stroke_file.storage.exists(old))

    def test_multiple_pages_keep_their_order_and_ink(self):
        client, rx = self.client_for(self.doc_user), self.open_pad()
        added = client.post(f"{BASE}{rx['id']}/pages/").json()
        added = client.post(f"{BASE}{rx['id']}/pages/").json()
        self.assertEqual([p["page_number"] for p in added["pages"]], [1, 2, 3])
        self.save(client, rx, added["pages"][1], document(stroke("on-two")))
        fresh = client.get(f"{BASE}{rx['id']}/").json()
        self.assertEqual([p["stroke_count"] for p in fresh["pages"]], [0, 1, 0])

    def test_removing_a_page_renumbers_and_keeps_the_rest(self):
        client, rx = self.client_for(self.doc_user), self.open_pad()
        added = client.post(f"{BASE}{rx['id']}/pages/").json()
        added = client.post(f"{BASE}{rx['id']}/pages/").json()
        keep = added["pages"][2]
        self.save(client, rx, keep, document(stroke("third")))
        after = client.delete(f"{BASE}{rx['id']}/pages/{added['pages'][1]['page_id']}/").json()
        self.assertEqual([p["page_number"] for p in after["pages"]], [1, 2])
        self.assertEqual(after["pages"][1]["page_id"], keep["page_id"])
        self.assertEqual(after["pages"][1]["stroke_count"], 1)

    def test_last_page_cannot_be_removed(self):
        client, rx = self.client_for(self.doc_user), self.open_pad()
        resp = client.delete(f"{BASE}{rx['id']}/pages/{rx['pages'][0]['page_id']}/")
        self.assertEqual(resp.status_code, 400)

    def test_page_limit(self):
        client, rx = self.client_for(self.doc_user), self.open_pad()
        for _ in range(29):
            self.assertEqual(client.post(f"{BASE}{rx['id']}/pages/").status_code, 201)
        self.assertEqual(client.post(f"{BASE}{rx['id']}/pages/").status_code, 400)

    def test_another_doctors_visit_is_refused(self):
        resp = self.client_for(self.doc_user).post(BASE, {"visit": self.other_visit.id}, format="json")
        self.assertEqual(resp.status_code, 400)
        self.assertFalse(HandwrittenPrescription.objects.exists())

    def test_invalid_ink_is_refused_and_nothing_is_stored(self):
        client, rx = self.client_for(self.doc_user), self.open_pad()
        bad = document(stroke("a", color="red"))
        self.assertEqual(self.save(client, rx, rx["pages"][0], bad).status_code, 400)
        offpage = document({**stroke("a"), "pts": [5000, 5, 0.5]})
        self.assertEqual(self.save(client, rx, rx["pages"][0], offpage).status_code, 400)
        self.assertEqual(PrescriptionPage.objects.get(page_id=rx["pages"][0]["page_id"]).revision, 0)


class ConflictAndRecoveryTests(PadTestCase):
    def test_stale_revision_is_a_conflict_not_an_overwrite(self):
        client, rx = self.client_for(self.doc_user), self.open_pad()
        page = rx["pages"][0]
        self.save(client, rx, page, document(stroke("device-a")))
        resp = self.save(client, rx, page, document(stroke("device-b")))
        self.assertEqual(resp.status_code, 409)
        self.assertEqual(int(resp.json()["details"]["server_revision"]), 1)
        kept = client.get(f"{BASE}{rx['id']}/pages/{page['page_id']}/").json()
        self.assertEqual(kept["document"]["strokes"][0]["id"], "device-a")

    def test_a_retried_save_whose_answer_was_lost_succeeds(self):
        client, rx = self.client_for(self.doc_user), self.open_pad()
        page = rx["pages"][0]
        self.assertEqual(self.save(client, rx, page).json()["revision"], 1)
        again = self.save(client, rx, page)
        self.assertEqual(again.status_code, 200)
        self.assertEqual(again.json()["revision"], 1)
        self.assertFalse(again.json()["changed"])

    def test_storage_failure_reports_failure_and_keeps_the_old_ink(self):
        from unittest import mock

        client, rx = self.client_for(self.doc_user), self.open_pad()
        first = self.save(client, rx, rx["pages"][0], document(stroke("kept"))).json()
        with mock.patch("django.core.files.storage.FileSystemStorage._save", side_effect=OSError("disk full")):
            resp = self.save(client, rx, first, document(stroke("lost")))
        self.assertEqual(resp.status_code, 503)
        got = client.get(f"{BASE}{rx['id']}/pages/{first['page_id']}/").json()
        self.assertEqual((got["revision"], got["document"]["strokes"][0]["id"]), (1, "kept"))

    def test_corrupted_file_is_detected_on_read(self):
        client, rx = self.client_for(self.doc_user), self.open_pad()
        saved = self.save(client, rx, rx["pages"][0]).json()
        row = PrescriptionPage.objects.get(page_id=saved["page_id"])
        with row.stroke_file.storage.open(row.stroke_file.name, "wb") as handle:
            handle.write(b'{"schema":1,"strokes":[]}')
        resp = client.get(f"{BASE}{rx['id']}/pages/{saved['page_id']}/")
        self.assertEqual(resp.status_code, 500)


class FinalizeAmendVoidTests(PadTestCase):
    def test_empty_prescription_cannot_be_finalized(self):
        client, rx = self.client_for(self.doc_user), self.open_pad()
        self.assertEqual(client.post(f"{BASE}{rx['id']}/finalize/").status_code, 400)

    def test_finalize_locks_the_prescription(self):
        client, rx = self.write_and_finalize()
        self.assertEqual((rx["status"], rx["is_editable"]), ("Finalized", False))
        self.assertTrue(rx["content_sha256"])
        page = rx["pages"][0]
        resp = client.put(f"{BASE}{rx['id']}/pages/{page['page_id']}/",
                          {"base_revision": page["revision"], "document": document(stroke("late"))}, format="json")
        self.assertEqual(resp.status_code, 409)
        self.assertEqual(client.post(f"{BASE}{rx['id']}/pages/").status_code, 409)
        self.assertEqual(client.delete(f"{BASE}{rx['id']}/pages/{page['page_id']}/").status_code, 409)

    def test_finalized_ink_is_untouched(self):
        client, rx = self.write_and_finalize()
        got = client.get(f"{BASE}{rx['id']}/pages/{rx['pages'][0]['page_id']}/").json()
        self.assertEqual(got["document"]["strokes"][0]["id"], "s1")

    def test_sign_after_finalize(self):
        client, rx = self.write_and_finalize()
        signed = client.post(f"{BASE}{rx['id']}/sign/").json()
        self.assertEqual(signed["status"], "Signed")
        self.assertIsNotNone(signed["signed_at"])
        self.assertEqual(client.post(f"{BASE}{rx['id']}/sign/").status_code, 409)

    def test_unverified_doctor_cannot_finalize_where_the_hospital_requires_verification(self):
        self.hospital.require_verified_doctors = True
        self.hospital.save()
        client, rx = self.client_for(self.doc_user), self.open_pad()
        self.save(client, rx, rx["pages"][0])
        self.assertEqual(client.post(f"{BASE}{rx['id']}/finalize/").status_code, 403)

    def test_amendment_is_a_new_draft_and_the_original_stays(self):
        client, original = self.write_and_finalize()
        resp = client.post(f"{BASE}{original['id']}/amend/")
        self.assertEqual(resp.status_code, 200, resp.content)
        amendment = resp.json()
        self.assertEqual((amendment["status"], amendment["amends"]), ("Draft", original["id"]))
        self.assertNotEqual(amendment["id"], original["id"])
        page = amendment["pages"][0]
        copy = client.get(f"{BASE}{amendment['id']}/pages/{page['page_id']}/").json()
        self.assertEqual(copy["document"]["strokes"][0]["id"], "s1")
        self.assertEqual(self.save(client, amendment, page, document(stroke("fixed"))).status_code, 200)
        untouched = client.get(f"{BASE}{original['id']}/pages/{original['pages'][0]['page_id']}/").json()
        self.assertEqual(untouched["document"]["strokes"][0]["id"], "s1")
        self.assertEqual(client.post(f"{BASE}{original['id']}/amend/").status_code, 409)

    def test_a_draft_is_not_amended(self):
        client, rx = self.client_for(self.doc_user), self.open_pad()
        self.assertEqual(client.post(f"{BASE}{rx['id']}/amend/").status_code, 409)

    def test_void_needs_a_reason_and_frees_the_visit_for_a_new_pad(self):
        client, rx = self.write_and_finalize()
        self.assertEqual(client.post(f"{BASE}{rx['id']}/void/", {"reason": ""}, format="json").status_code, 400)
        voided = client.post(f"{BASE}{rx['id']}/void/", {"reason": "Wrong patient"}, format="json").json()
        self.assertEqual((voided["status"], voided["void_reason"]), ("Voided", "Wrong patient"))
        fresh = self.open_pad()
        self.assertNotEqual(fresh["id"], rx["id"])
        self.assertEqual(fresh["status"], "Draft")

    def test_author_cannot_void_a_signed_prescription_but_the_admin_can(self):
        client, rx = self.write_and_finalize()
        client.post(f"{BASE}{rx['id']}/sign/")
        self.assertFalse(client.get(f"{BASE}{rx['id']}/").json()["can"]["void"])
        self.assertEqual(client.post(f"{BASE}{rx['id']}/void/", {"reason": "Changed my mind"}, format="json").status_code, 403)
        admin = self.client_for(self.admin_user)
        self.assertEqual(admin.post(f"{BASE}{rx['id']}/void/", {"reason": "Admin correction"}, format="json").status_code, 200)

    def test_voiding_the_original_also_voids_its_open_amendment(self):
        client, original = self.write_and_finalize()
        amendment = client.post(f"{BASE}{original['id']}/amend/").json()
        self.assertEqual(client.post(f"{BASE}{original['id']}/void/", {"reason": "Wrong patient"}, format="json").status_code, 200)
        self.assertEqual(client.get(f"{BASE}{amendment['id']}/").json()["status"], "Voided")

    def test_another_doctor_sees_only_finished_documents(self):
        put_in_care(self.other_doc_user, self.hospital, self.patient)
        client, rx = self.client_for(self.doc_user), self.open_pad()
        other = self.client_for(self.other_doc_user)
        self.assertEqual(other.get(f"{BASE}{rx['id']}/").status_code, 404)
        self.assertEqual(self.save(client, rx, rx["pages"][0]).status_code, 200)
        client.post(f"{BASE}{rx['id']}/finalize/")
        self.assertEqual(other.get(f"{BASE}{rx['id']}/").status_code, 200)

    def test_opening_a_document_is_audited_once_and_page_reads_are_not(self):
        client, rx = self.write_and_finalize()
        client.get(f"{BASE}{rx['id']}/")
        client.get(f"{BASE}{rx['id']}/pages/{rx['pages'][0]['page_id']}/")
        reads = AuditLog.objects.filter(object_id=str(rx["id"]), action="handwritten_rx.read").count()
        self.assertEqual(reads, 1)
        self.assertFalse(AuditLog.objects.filter(action="handwritten_rx.read_page").exists())

    def test_there_is_no_way_to_delete_a_prescription(self):
        client, rx = self.write_and_finalize()
        self.assertEqual(client.delete(f"{BASE}{rx['id']}/").status_code, 405)
        self.assertTrue(HandwrittenPrescription.objects.filter(pk=rx["id"]).exists())

    def test_history_lists_every_event_with_who_and_page_snapshots(self):
        client, rx = self.write_and_finalize()
        client.post(f"{BASE}{rx['id']}/sign/")
        client.post(f"{BASE}{rx['id']}/amend/")
        events = client.get(f"{BASE}{rx['id']}/history/").json()["results"]
        self.assertEqual([e["event"] for e in events], ["created", "finalized", "signed", "amendment_started"])
        self.assertEqual(events[1]["pages"][0]["stroke_count"], 1)
        self.assertEqual(events[1]["actor"]["name"], "pad_doc")
        self.assertEqual(PrescriptionVersion.objects.filter(prescription_id=rx["id"]).count(), 4)

    def test_actions_are_audited(self):
        client, rx = self.write_and_finalize()
        client.get(f"{BASE}{rx['id']}/pdf/")
        client.post(f"{BASE}{rx['id']}/void/", {"reason": "Entered by mistake"}, format="json")
        actions = set(AuditLog.objects.filter(object_id=str(rx["id"])).values_list("action", flat=True))
        self.assertTrue({"handwritten_rx.create", "handwritten_rx.finalize", "handwritten_rx.pdf",
                         "handwritten_rx.void"} <= actions)
        entry = AuditLog.objects.get(action="handwritten_rx.finalize", object_id=str(rx["id"]))
        self.assertEqual((entry.user_id, entry.hospital_id), (self.doc_user.id, self.hospital.id))


class NoOrdersTests(PadTestCase):
    def test_handwriting_never_creates_a_structured_prescription_or_order(self):
        from billing.models import Invoice
        from pharmacy.models import Sale

        client, rx = self.write_and_finalize()
        client.post(f"{BASE}{rx['id']}/sign/")
        client.get(f"{BASE}{rx['id']}/pdf/")
        self.assertEqual((Prescription.objects.count(), Sale.objects.count(), Invoice.objects.count()), (0, 0, 0))


class PathTests(PadTestCase):
    def test_a_malformed_page_id_is_a_404(self):
        client, rx = self.client_for(self.doc_user), self.open_pad()
        self.assertEqual(client.get(f"{BASE}{rx['id']}/pages/1/").status_code, 404)
        self.assertEqual(client.put(f"{BASE}{rx['id']}/pages/not-a-uuid/", {}, format="json").status_code, 404)
