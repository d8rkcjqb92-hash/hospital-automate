"""
Connections to a model that can be cut from another thread, and that go only
where they may. ``requests`` offers neither: closing a response does not wake a
thread that waits for the model's first word.
"""
from __future__ import annotations

import socket
import threading
from typing import Callable

from requests.adapters import HTTPAdapter
from urllib3.connection import HTTPConnection, HTTPSConnection
from urllib3.connectionpool import HTTPConnectionPool, HTTPSConnectionPool


class Cancellation:
    """Ends a model call from outside: call it to ask, ``cancel()`` to end the call at once."""

    def __init__(self):
        self._lock = threading.Lock()
        self._cancelled = False
        self._socket: socket.socket | None = None

    def __call__(self) -> bool:
        return self._cancelled

    def attach(self, connected: socket.socket) -> None:
        """The socket now in use. Cut immediately when the call was cancelled while connecting."""
        with self._lock:
            self._socket = connected
            if self._cancelled:
                self._cut()

    def cancel(self) -> None:
        with self._lock:
            self._cancelled = True
            self._cut()

    def _cut(self) -> None:
        if self._socket is None:
            return
        try:
            # The plain socket method: the TLS one would touch state the reading thread is using.
            socket.socket.shutdown(self._socket, socket.SHUT_RDWR)
        except OSError:
            pass  # Already closed: the call ended by itself.


def _reporting(base: type, on_connect: Callable[[socket.socket], None]) -> type:
    class Connection(base):
        def connect(self):
            super().connect()
            try:
                on_connect(self.sock)
            except Exception:
                self.close()
                raise

    return Connection


class ReportingAdapter(HTTPAdapter):
    """Hands every new connection to ``on_connect`` before a request is sent; it may refuse by raising."""

    def __init__(self, on_connect: Callable[[socket.socket], None]):
        self._on_connect = on_connect
        super().__init__()

    def init_poolmanager(self, *args, **kwargs):
        super().init_poolmanager(*args, **kwargs)

        class HttpPool(HTTPConnectionPool):
            ConnectionCls = _reporting(HTTPConnection, self._on_connect)

        class HttpsPool(HTTPSConnectionPool):
            ConnectionCls = _reporting(HTTPSConnection, self._on_connect)

        self.poolmanager.pool_classes_by_scheme = {"http": HttpPool, "https": HttpsPool}
