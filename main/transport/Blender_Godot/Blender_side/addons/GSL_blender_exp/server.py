# SPDX-FileCopyrightText: 2025 D.Jorkin
# SPDX-License-Identifier: GPL-3.0-or-later

"""Local HTTP server for the GSL Blender exporter."""
from __future__ import annotations

import json
import socket
import threading
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import urlparse

from .config import HOST, PORT
from .exporter import collect_material_data

_server: HTTPServer | None = None


class GSLRequestHandler(BaseHTTPRequestHandler):
    timeout = 5

    def do_GET(self):
        path = urlparse(self.path).path
        if path == "/status":
            self._send_json(200, {"service": "GSL", "status": "ready"})
        elif path == "/link":
            try:
                data = collect_material_data()
            except Exception as exc:
                self._send_json(500, {"error": str(exc)})
                return
            self._send_json(200, data)
        else:
            self.send_error(404)

    def log_message(self, format, *args):
        pass

    def _send_json(self, status: int, data: dict):
        payload = json.dumps(data, ensure_ascii=False).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)


def launch_server() -> None:
    global _server
    if _server is not None:
        return
    server = HTTPServer((HOST, PORT), GSLRequestHandler, bind_and_activate=False)
    try:
        if hasattr(socket, "SO_EXCLUSIVEADDRUSE"):
            server.allow_reuse_address = False
            server.socket.setsockopt(socket.SOL_SOCKET, socket.SO_EXCLUSIVEADDRUSE, 1)
        server.server_bind()
        server.server_activate()
        threading.Thread(target=server.serve_forever, daemon=True).start()
    except Exception:
        server.server_close()
        raise
    _server = server


def stop_server() -> None:
    global _server
    if _server is None:
        return
    _server.shutdown()
    _server.server_close()
    _server = None
