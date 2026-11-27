#!/usr/bin/env python3
"""Local Connections API for the TUI Trip Planner challenge."""

from __future__ import annotations

import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import unquote, urlparse

HOST = "0.0.0.0"
PORT = 8000

CONNECTIONS = [
    {
        "from": "London",
        "to": "Paris",
        "price": 79,
        "fromCoordinates": {"lat": 51.5074, "lng": -0.1278},
        "toCoordinates": {"lat": 48.8566, "lng": 2.3522},
    },
    {
        "from": "Paris",
        "to": "London",
        "price": 85,
        "fromCoordinates": {"lat": 48.8566, "lng": 2.3522},
        "toCoordinates": {"lat": 51.5074, "lng": -0.1278},
    },
    {
        "from": "Paris",
        "to": "Rome",
        "price": 110,
        "fromCoordinates": {"lat": 48.8566, "lng": 2.3522},
        "toCoordinates": {"lat": 41.9028, "lng": 12.4964},
    },
    {
        "from": "London",
        "to": "Rome",
        "price": 250,
        "fromCoordinates": {"lat": 51.5074, "lng": -0.1278},
        "toCoordinates": {"lat": 41.9028, "lng": 12.4964},
    },
    {
        "from": "Paris",
        "to": "Barcelona",
        "price": 90,
        "fromCoordinates": {"lat": 48.8566, "lng": 2.3522},
        "toCoordinates": {"lat": 41.3874, "lng": 2.1686},
    },
    {
        "from": "Barcelona",
        "to": "Lisbon",
        "price": 70,
        "fromCoordinates": {"lat": 41.3874, "lng": 2.1686},
        "toCoordinates": {"lat": 38.7223, "lng": -9.1393},
    },
    {
        "from": "Amsterdam",
        "to": "London",
        "price": 60,
        "fromCoordinates": {"lat": 52.3676, "lng": 4.9041},
        "toCoordinates": {"lat": 51.5074, "lng": -0.1278},
    },
    {
        "from": "London",
        "to": "Amsterdam",
        "price": 65,
        "fromCoordinates": {"lat": 51.5074, "lng": -0.1278},
        "toCoordinates": {"lat": 52.3676, "lng": 4.9041},
    },
    {
        "from": "Amsterdam",
        "to": "Berlin",
        "price": 75,
        "fromCoordinates": {"lat": 52.3676, "lng": 4.9041},
        "toCoordinates": {"lat": 52.52, "lng": 13.405},
    },
    {
        "from": "Berlin",
        "to": "Amsterdam",
        "price": 80,
        "fromCoordinates": {"lat": 52.52, "lng": 13.405},
        "toCoordinates": {"lat": 52.3676, "lng": 4.9041},
    },
    {
        "from": "Berlin",
        "to": "Prague",
        "price": 55,
        "fromCoordinates": {"lat": 52.52, "lng": 13.405},
        "toCoordinates": {"lat": 50.0755, "lng": 14.4378},
    },
    {
        "from": "Prague",
        "to": "Munich",
        "price": 40,
        "fromCoordinates": {"lat": 50.0755, "lng": 14.4378},
        "toCoordinates": {"lat": 48.1351, "lng": 11.582},
    },
    {
        "from": "Munich",
        "to": "Rome",
        "price": 95,
        "fromCoordinates": {"lat": 48.1351, "lng": 11.582},
        "toCoordinates": {"lat": 41.9028, "lng": 12.4964},
    },
    {
        "from": "Paris",
        "to": "Berlin",
        "price": 120,
        "fromCoordinates": {"lat": 48.8566, "lng": 2.3522},
        "toCoordinates": {"lat": 52.52, "lng": 13.405},
    },
    {
        "from": "Rome",
        "to": "Barcelona",
        "price": 100,
        "fromCoordinates": {"lat": 41.9028, "lng": 12.4964},
        "toCoordinates": {"lat": 41.3874, "lng": 2.1686},
    },
    {
        "from": "London",
        "to": "Berlin",
        "price": 10,
        "fromCoordinates": {"lat": 51.5074, "lng": -0.1278},
        "toCoordinates": {"lat": 52.52, "lng": 13.405},
    },
    {
        "from": "Berlin",
        "to": "Munich",
        "price": 80,
        "fromCoordinates": {"lat": 52.52, "lng": 13.405},
        "toCoordinates": {"lat": 48.1351, "lng": 11.582},
    },
    {
        "from": "London",
        "to": "Munich",
        "price": 400,
        "fromCoordinates": {"lat": 51.5074, "lng": -0.1278},
        "toCoordinates": {"lat": 48.1351, "lng": 11.582},
    },
]

CITY_COLORS = {
    "Amsterdam": "#1B6CA8",
    "Barcelona": "#E07A3D",
    "Berlin": "#3D5A80",
    "Lisbon": "#C45C26",
    "London": "#00A0C8",
    "Munich": "#2A9D8F",
    "Paris": "#4C6EF5",
    "Prague": "#8E44AD",
    "Reykjavik": "#2C3E50",
    "Rome": "#C0392B",
}

CITIES = [
    {"name": name, "imageUrl": f"/assets/cities/{name.lower()}.svg"}
    for name in sorted(CITY_COLORS)
]


def _svg(name: str, color: str) -> bytes:
    body = f"""<svg xmlns="http://www.w3.org/2000/svg" width="800" height="480" viewBox="0 0 800 480">
  <rect width="800" height="480" fill="{color}"/>
  <circle cx="640" cy="90" r="48" fill="rgba(255,255,255,0.18)"/>
  <text x="400" y="255" text-anchor="middle" fill="white" font-size="52" font-family="Arial, sans-serif">{name}</text>
</svg>"""
    return body.encode("utf-8")


class Handler(BaseHTTPRequestHandler):
    def log_message(self, format: str, *args) -> None:  # noqa: A003
        print(f"[api] {self.address_string()} {args[0]}")

    def _cors(self) -> None:
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "*")

    def do_OPTIONS(self) -> None:  # noqa: N802
        self.send_response(204)
        self._cors()
        self.end_headers()

    def do_GET(self) -> None:  # noqa: N802
        parsed = urlparse(self.path)
        path = unquote(parsed.path).rstrip("/") or "/"

        if path == "/health":
            return self._json(200, {"status": "ok"})
        if path == "/connections":
            return self._json(200, {"connections": CONNECTIONS})
        if path == "/cities":
            return self._json(200, {"cities": CITIES})
        if path.startswith("/assets/cities/") and path.endswith(".svg"):
            slug = path.rsplit("/", 1)[-1][:-4]
            match = next((n for n in CITY_COLORS if n.lower() == slug), None)
            if match is None:
                return self._json(404, {"error": "unknown city illustration"})
            payload = _svg(match, CITY_COLORS[match])
            self.send_response(200)
            self._cors()
            self.send_header("Content-Type", "image/svg+xml; charset=utf-8")
            self.send_header("Content-Length", str(len(payload)))
            self.end_headers()
            self.wfile.write(payload)
            return
        self._json(404, {"error": "not found", "path": path})

    def _json(self, status: int, body: object) -> None:
        payload = json.dumps(body).encode("utf-8")
        self.send_response(status)
        self._cors()
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)


def main() -> None:
    server = ThreadingHTTPServer((HOST, PORT), Handler)
    print(f"Connections API listening on http://127.0.0.1:{PORT}")
    print("GET /connections  GET /cities  GET /health  GET /assets/cities/<city>.svg")
    server.serve_forever()


if __name__ == "__main__":
    main()
