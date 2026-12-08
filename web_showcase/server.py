"""Static server dengan Gzip compression & Cache-Control untuk web_showcase."""

from __future__ import annotations

import gzip
import mimetypes
import pathlib
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

ROOT = pathlib.Path(__file__).resolve().parent
CACHEABLE_EXT = {".css", ".js", ".svg", ".png", ".jpg", ".webp", ".woff2"}


class OptimizedStaticHandler(BaseHTTPRequestHandler):
    def do_GET(self) -> None:
        raw_path = self.path.split("?", 1)[0]
        rel = "index.html" if raw_path == "/" else raw_path.lstrip("/")
        target = (ROOT / rel).resolve()
        if not str(target).startswith(str(ROOT)) or not target.is_file():
            self.send_error(404, "Not Found")
            return

        data = target.read_bytes()
        ctype, _ = mimetypes.guess_type(str(target))
        if not ctype:
            ctype = "application/octet-stream"
        if ctype.startswith("text/") or ctype == "application/javascript":
            ctype = f"{ctype}; charset=utf-8"

        accept_enc = self.headers.get("Accept-Encoding", "")
        use_gzip = "gzip" in accept_enc and len(data) >= 256
        payload = gzip.compress(data, compresslevel=6) if use_gzip else data

        self.send_response(200)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(payload)))
        self.send_header("Vary", "Accept-Encoding")
        if target.suffix.lower() in CACHEABLE_EXT:
            self.send_header("Cache-Control", "public, max-age=31536000, immutable")
        else:
            self.send_header("Cache-Control", "public, max-age=300")
        if use_gzip:
            self.send_header("Content-Encoding", "gzip")
        self.end_headers()
        self.wfile.write(payload)

    def log_message(self, format: str, *args: object) -> None:
        return


if __name__ == "__main__":
    server = ThreadingHTTPServer(("127.0.0.1", 8081), OptimizedStaticHandler)
    print("Serving optimized web_showcase at http://127.0.0.1:8081")
    server.serve_forever()
