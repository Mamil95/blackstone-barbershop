"""Test keamanan endpoint /api/ai/scan-face.

Jalankan: python test_app.py
Butuh: fastapi, httpx, pillow (sudah ada di requirements.txt)
"""

import base64
import hashlib
import hmac
import io
import json
import os
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

SECRET = "test-secret-key-minimal-32-characters-long!!"
os.environ["AI_JWT_SECRET"] = SECRET

from PIL import Image
from fastapi.testclient import TestClient

import app as app_module


def make_token(role="ROLE_CUSTOMER", sub="2", exp_delta=3600):
    def b64(data):
        return base64.urlsafe_b64encode(data).replace(b"=", b"").decode()

    header = b64(json.dumps({"alg": "HS256", "typ": "JWT"}).encode())
    payload = b64(
        json.dumps({"sub": sub, "role": role, "exp": int(time.time()) + exp_delta}).encode()
    )
    unsigned = header + "." + payload
    sig = hmac.new(SECRET.encode(), unsigned.encode("ascii"), hashlib.sha256).digest()
    return unsigned + "." + b64(sig)


def make_image(width=640, height=480, fmt="JPEG"):
    buf = io.BytesIO()
    Image.new("RGB", (width, height), color=(120, 90, 60)).save(buf, format=fmt)
    return buf.getvalue()


TOKEN = make_token()
AUTH = {"Authorization": "Bearer " + TOKEN}

client = TestClient(app_module.app)
fails = []


def check(name, condition, detail=""):
    if condition:
        print("PASS   {}".format(name))
    else:
        fails.append(name)
        print("FAIL   {}  {}".format(name, detail))


print("=== health (tanpa auth) ===")
r = client.get("/api/ai/health")
check("200 OK", r.status_code == 200, r.status_code)
check("auth_configured true", r.json().get("auth_configured") is True, r.json())
check("max_upload_mb = 5", r.json().get("max_upload_mb") == 5, r.json())

print()
print("=== scan-face: autentikasi ===")
r = client.post("/api/ai/scan-face", files={"file": ("face.jpg", make_image(), "image/jpeg")})
check("tanpa token -> 401", r.status_code == 401, r.status_code)

r = client.post(
    "/api/ai/scan-face",
    files={"file": ("face.jpg", make_image(), "image/jpeg")},
    headers={"Authorization": "Bearer invalid.jwt.value"},
)
check("token palsu -> 401", r.status_code == 401, r.status_code)

r = client.post(
    "/api/ai/scan-face",
    files={"file": ("face.jpg", make_image(), "image/jpeg")},
    headers={"Authorization": "Bearer " + make_token(exp_delta=-10)},
)
check("token kedaluwarsa -> 401", r.status_code == 401, r.status_code)

r = client.post(
    "/api/ai/scan-face",
    files={"file": ("face.jpg", make_image(), "image/jpeg")},
    headers={"Authorization": "Basic " + TOKEN},
)
check("scheme salah -> 401", r.status_code == 401, r.status_code)

print()
print("=== scan-face: validasi upload ===")
r = client.post(
    "/api/ai/scan-face", files={"file": ("face.jpg", make_image(), "image/jpeg")}, headers=AUTH
)
check("upload valid -> 200", r.status_code == 200, r.status_code)
body = r.json()
check("face_detected true", body.get("face_detected") is True, body)
check("face_shape OVAL", body.get("face_shape") == "OVAL", body)
check("rekomendasi 5 gaya", len(body.get("recommendations", [])) == 5, len(body.get("recommendations", [])))
check("tidak ada field gambar mentah", "image_bytes" not in body and "raw" not in body, list(body))

r = client.post(
    "/api/ai/scan-face", files={"file": ("x.gif", make_image(), "image/gif")}, headers=AUTH
)
check("tipe konten salah -> 415", r.status_code == 415, r.status_code)

r = client.post(
    "/api/ai/scan-face", files={"file": ("evil.jpg", b"ini bukan gambar sama sekali", "image/jpeg")}, headers=AUTH
)
check("bukan gambar -> 400", r.status_code == 400, r.status_code)

r = client.post(
    "/api/ai/scan-face", files={"file": ("small.jpg", make_image(50, 50), "image/jpeg")}, headers=AUTH
)
check("resolusi kecil -> 400", r.status_code == 400, r.status_code)

r = client.post("/api/ai/scan-face", files={"file": ("empty.jpg", b"", "image/jpeg")}, headers=AUTH)
check("file kosong -> 400", r.status_code == 400, r.status_code)

oversize = b"\xff\xd8\xff\xe0" + b"0" * (6 * 1024 * 1024)
r = client.post("/api/ai/scan-face", files={"file": ("big.jpg", oversize, "image/jpeg")}, headers=AUTH)
check("file > 5MB -> 413", r.status_code == 413, r.status_code)

print()
print("=== recommendations endpoint ===")
r = client.get("/api/ai/recommendations/OVAL")
check("tanpa auth -> 401", r.status_code == 401, r.status_code)

r = client.get("/api/ai/recommendations/OVAL", headers=AUTH)
check("dengan auth -> 200", r.status_code == 200, r.status_code)
check("OVAL -> 5 item", len(r.json()) == 5, len(r.json()))

r = client.get("/api/ai/recommendations/SQUARE", headers=AUTH)
check("SQUARE -> 2 item", len(r.json()) == 2, len(r.json()))

r = client.get("/api/ai/recommendations/UNKNOWN", headers=AUTH)
check("shape tak dikenal -> fallback OVAL", len(r.json()) == 5, len(r.json()))

print()
print("=== CORS ===")
r = client.options(
    "/api/ai/scan-face",
    headers={
        "Origin": "https://evil.example.com",
        "Access-Control-Request-Method": "POST",
    },
)
check("origin asing tidak diizinkan", r.headers.get("access-control-allow-origin") is None,
      r.headers.get("access-control-allow-origin"))
check("tidak ada allow-credentials", r.headers.get("access-control-allow-credentials") is None,
      r.headers.get("access-control-allow-credentials"))

r = client.options(
    "/api/ai/scan-face",
    headers={
        "Origin": "http://localhost:8080",
        "Access-Control-Request-Method": "POST",
    },
)
check("origin lokal diizinkan", r.headers.get("access-control-allow-origin") == "http://localhost:8080",
      r.headers.get("access-control-allow-origin"))

print()
print("=" * 60)
if fails:
    print("FAILED ({}): {}".format(len(fails), ", ".join(fails)))
    sys.exit(1)
print("ALL TESTS PASSED")