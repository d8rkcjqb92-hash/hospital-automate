"""Server-Sent Events over a plain WSGI response."""
from __future__ import annotations

import json
import logging
from typing import Iterator

from django.http import StreamingHttpResponse

from chatbot.services.turn_service import Event

logger = logging.getLogger(__name__)

_FAILED = Event("error", {"code": "failed", "message": "Something went wrong. Please try again."})


def encode(event: Event) -> str:
    if event.kind == "ping":
        # A comment: keeps proxies from closing a quiet connection; clients ignore it.
        return ": ping\n\n"
    # JSON keeps line breaks inside one data line.
    return f"event: {event.kind}\ndata: {json.dumps(event.data, ensure_ascii=False)}\n\n"


class _Frames:
    """
    Encoded frames. A class rather than a generator, so that close() (called by
    Django when the client disconnects) always reaches the answer underneath.
    """

    def __init__(self, events: Iterator[Event]):
        self._events = events

    def __iter__(self):
        return self

    def __next__(self) -> str:
        try:
            return encode(next(self._events))
        except StopIteration:
            raise
        except Exception:
            # The 200 status is already sent; tell the client inside the stream.
            # The failed generator is finished, so the next call ends the stream.
            logger.exception("chatbot: stream failed")
            return encode(_FAILED)

    def close(self) -> None:
        close = getattr(self._events, "close", None)
        if close is not None:
            close()


def event_stream_response(events: Iterator[Event]) -> StreamingHttpResponse:
    response = StreamingHttpResponse(_Frames(events), content_type="text/event-stream; charset=utf-8")
    response["Cache-Control"] = "no-cache, no-store, no-transform"
    # nginx must pass each event on at once.
    response["X-Accel-Buffering"] = "no"
    return response
