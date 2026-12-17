"""Synthetic hospitals, people and a stand-in model server for the chatbot tests."""
import json
import threading
import uuid
from contextlib import contextmanager
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

from django.contrib.auth import get_user_model
from django.test import override_settings
from rest_framework.test import APIClient

from hospital.models import Hospital
from patients.models import Patient, PatientHospital
from users.models import StaffHospitalMembership, StaffProfile

CHAT_URL = "/api/chatbot/chat/"
STREAM_URL = "/api/chatbot/chat/stream/"
CONVERSATIONS_URL = "/api/chatbot/conversations/"
STATUS_URL = "/api/chatbot/status/"


def conversation_url(pk):
    return f"{CONVERSATIONS_URL}{pk}/"


def generation_url(pk, action=""):
    return f"/api/chatbot/generations/{pk}/{action}"


def make_hospital(name="Test Hospital", **fields):
    return Hospital.objects.create(name=name, code=f"H{uuid.uuid4().hex[:8].upper()}", **fields)


def make_staff(hospital, role="Admin", **profile):
    uid = uuid.uuid4().hex[:8]
    user = get_user_model().objects.create_user(f"staff_{uid}", email=f"staff_{uid}@example.test")
    staff = StaffProfile.objects.create(
        user=user, role=role, employee_id=f"EMP{uid}", **{"is_active_staff": True, **profile}
    )
    StaffHospitalMembership.objects.create(staff=staff, hospital=hospital, role=role, is_active=True)
    return user


def make_patient(hospital, name="Test Patient", uhid=None, with_login=True, **fields):
    uid = uuid.uuid4().hex[:8]
    user = get_user_model().objects.create_user(f"patient_{uid}", email=f"patient_{uid}@example.test") if with_login else None
    patient = Patient.objects.create(user=user, name=name, hospital=hospital, **fields)
    PatientHospital.objects.create(patient=patient, hospital=hospital, uhid=uhid or f"TP-2026-{uid}")
    return user, patient


def client_for(user):
    client = APIClient()
    client.force_authenticate(user=user)
    return client


def ask(user, hospital, message, url=CHAT_URL, **extra):
    return client_for(user).post(url, {"message": message, "hospital_id": hospital.pk, **extra}, format="json")


def reply_of(user, hospital, message, **extra):
    response = ask(user, hospital, message, **extra)
    assert response.status_code == 200, response.content
    return response.json()["reply"]


def hang_up(response):
    """
    The client has gone: end a stream that was being read. Closing the test
    client's own wrapper closes the response as a server would, and keeps the
    end of the request from closing the test's database connection.
    """
    response._iterator.close()


def parse_events(text):
    """[(kind, data)] of a finished event stream, heartbeats left out."""
    events = []
    for frame in text.split("\n\n"):
        if frame.startswith("event: "):
            head, body = frame.split("\n", 1)
            events.append((head[len("event: "):], json.loads(body[len("data: "):])))
    return events


def stream_events(user, hospital, message, **extra):
    response = ask(user, hospital, message, url=STREAM_URL, **extra)
    assert response.status_code == 200, response.content
    return parse_events(b"".join(response.streaming_content).decode())


def shown_text(events):
    """What a client following the contract displays at the end."""
    shown = ""
    for kind, data in events:
        if kind == "delta":
            shown += data["text"]
        elif kind == "replace":
            shown = data["text"]
    return shown


class FakeModel:
    """
    An OpenAI-compatible server on a real socket. ``script`` is a list of
    answers, one per request (the last repeats): an int is an HTTP status, a
    list holds the pieces to stream; a threading.Event in it is waited for,
    and "CUT" ends the connection without finishing.
    """

    def __init__(self, *script):
        self.script = list(script)
        self.requests = []
        self.headers = []
        self.disconnected = threading.Event()
        fake = self

        class Handler(BaseHTTPRequestHandler):
            protocol_version = "HTTP/1.1"

            def log_message(self, *args):
                pass

            def do_GET(self):
                self.send_response(200)
                self.send_header("Content-Length", "2")
                self.end_headers()
                self.wfile.write(b"{}")

            def do_POST(self):
                body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
                fake.requests.append(body)
                fake.headers.append(dict(self.headers))
                answer = fake.script[min(len(fake.requests), len(fake.script)) - 1]
                if isinstance(answer, int):
                    self.send_response(answer)
                    self.send_header("Content-Length", "0")
                    self.end_headers()
                    return
                self.send_response(200)
                self.send_header("Content-Type", "text/event-stream")
                self.send_header("Transfer-Encoding", "chunked")
                self.end_headers()
                try:
                    self._pieces(answer)
                except OSError:
                    fake.disconnected.set()
                    self.close_connection = True

            def _chunk(self, line):
                data = f"data: {line}\n\n".encode()
                self.wfile.write(f"{len(data):x}\r\n".encode() + data + b"\r\n")
                self.wfile.flush()

            def _pieces(self, pieces):
                for piece in pieces:
                    if isinstance(piece, threading.Event):
                        piece.wait(10)
                    elif piece == "CUT":
                        self.wfile.write(b"0\r\n\r\n")
                        return
                    else:
                        self._chunk(json.dumps({"choices": [{"delta": {"content": piece}}]}))
                self._chunk(json.dumps({"choices": [{"delta": {}, "finish_reason": "stop"}]}))
                self._chunk("[DONE]")
                self.wfile.write(b"0\r\n\r\n")

        class Server(ThreadingHTTPServer):
            daemon_threads = True

            def handle_error(self, request, client_address):
                """A client that hangs up is part of these tests, not an error."""

        self.server = Server(("127.0.0.1", 0), Handler)
        self.url = f"http://127.0.0.1:{self.server.server_port}/v1"

    def __enter__(self):
        threading.Thread(target=self.server.serve_forever, kwargs={"poll_interval": 0.01}, daemon=True).start()
        return self

    def __exit__(self, *exc):
        self.server.shutdown()
        self.server.server_close()


@contextmanager
def local_model(*script, **settings):
    """The chatbot with its AI switched on and a stand-in local model."""
    from django.core.cache import cache

    cache.clear()
    with FakeModel(*script) as model, override_settings(
        CHATBOT_AI_ENABLED=True, CHATBOT_LOCAL_BASE_URL=model.url, CHATBOT_LOCAL_MODEL="medgemma2", **settings
    ):
        yield model
    cache.clear()
