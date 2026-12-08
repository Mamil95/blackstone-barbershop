"""Blackstone AI Vision Engine.

Endpoint `/api/ai/scan-face` memproses gambar wajah lalu langsung membuangnya.
Tidak ada foto yang ditulis ke disk maupun database, dan tidak ada isi gambar
yang ditulis ke log.
"""

from __future__ import annotations

import io
import os
import time
from typing import List, Optional

from fastapi import Depends, FastAPI, File, Header, HTTPException, UploadFile
from fastapi.middleware.cors import CORSMiddleware
from PIL import Image, UnidentifiedImageError
from pydantic import BaseModel

from security import (
    JwtConfigurationError,
    Principal,
    extract_bearer_token,
    get_ai_secret,
    verify_token,
)

MAX_UPLOAD_BYTES = 5 * 1024 * 1024  # 5 MB
MIN_IMAGE_DIMENSION = 120
MAX_IMAGE_PIXELS = 20_000_000  # guard terhadap image bomb
ALLOWED_CONTENT_TYPES = ("image/jpeg", "image/jpg", "image/png", "image/webp")
ALLOWED_ORIGINS = [
    origin.strip()
    for origin in os.environ.get(
        "AI_CORS_ALLOWED_ORIGINS", "http://localhost:3000,http://localhost:8080"
    ).split(",")
    if origin.strip()
]

app = FastAPI(
    title="Blackstone Barbershop AI Vision Engine",
    description="Face shape detection & hairstyle matching API for mobile Flutter client",
    version="1.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=ALLOWED_ORIGINS,
    # Wajib False: allow_origins="*" bersama kredensial adalah kombinasi berbahaya.
    allow_credentials=False,
    allow_methods=["GET", "POST"],
    allow_headers=["Authorization", "Content-Type", "Accept"],
)


class HairstyleRecommendation(BaseModel):
    id: str
    name: str
    tagline: str
    match_percentage: int
    image_url: str
    description: str
    styling_tips: str
    recommended_fade: str
    barber_notes: str


class FaceScanResponse(BaseModel):
    success: bool
    face_detected: bool
    face_shape: str
    confidence: float
    proportions: dict
    recommendations: List[HairstyleRecommendation]
    processing_time_ms: int


# Style database mapped to face shapes
STYLE_DATABASE = {
    "OVAL": [
        HairstyleRecommendation(
            id="french-crop",
            name="French Crop",
            tagline="Minimalist & Textured",
            match_percentage=98,
            image_url="https://images.unsplash.com/photo-1503951914875-452162b0f3f1?auto=format&fit=crop&w=500&q=80",
            description="Potongan modern bertekstur di bagian atas dengan pinggiran pendek rata, sangat cocok untuk struktur wajah oval yang seimbang.",
            styling_tips="Gunakan matte clay atau sea salt spray untuk tekstur natural.",
            recommended_fade="Mid Drop Fade",
            barber_notes="Sesuaikan dengan bentuk wajah oval, berikan sedikit tekstur pada bagian atas.",
        ),
        HairstyleRecommendation(
            id="pompadour",
            name="Pompadour",
            tagline="Classic & Elegant",
            match_percentage=92,
            image_url="https://images.unsplash.com/photo-1622286342621-4bd786c2447c?auto=format&fit=crop&w=500&q=80",
            description="Gaya klasik berkarakter dengan volume tinggi di bagian depan disisir ke belakang, memberi kesan rapi dan maskulin.",
            styling_tips="Blow dry dengan sisir bulat lalu kunci dengan pomade oil-based atau water-based berkilau.",
            recommended_fade="Low Taper Fade",
            barber_notes="Jaga volume jambul depan tetap kokoh, tapering halus di pelipis.",
        ),
        HairstyleRecommendation(
            id="undercut",
            name="Undercut",
            tagline="Edgy & Sharp",
            match_percentage=85,
            image_url="https://images.unsplash.com/photo-1585747860715-2ba37e788b70?auto=format&fit=crop&w=500&q=80",
            description="Kontras tajam antara bagian atas yang dibiarkan panjang dengan sisi samping yang dicukur pendek rapi.",
            styling_tips="Sisir ke belakang dengan pomade strong hold.",
            recommended_fade="High Skin Fade",
            barber_notes="Transisi tegas antara sisi samping dan atas.",
        ),
        HairstyleRecommendation(
            id="textured-quiff",
            name="Textured Quiff",
            tagline="Casual & Dynamic",
            match_percentage=80,
            image_url="https://images.unsplash.com/photo-1519085360753-af0119f7cbe7?auto=format&fit=crop&w=500&q=80",
            description="Rambut bagian depan diangkat ke atas dengan tekstur natural yang fleksibel dan santai.",
            styling_tips="Aplikasikan hair powder pada akar rambut untuk ekstra volume.",
            recommended_fade="Mid Fade",
            barber_notes="Potong point-cut di atas untuk memaksimalkan tekstur.",
        ),
        HairstyleRecommendation(
            id="buzz-cut-fade",
            name="Buzz Cut Fade",
            tagline="Clean & Bold",
            match_percentage=75,
            image_url="https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=500&q=80",
            description="Potongan ultra-pendek seragam dengan gradasi halus di pelipis dan leher.",
            styling_tips="Bebas perawatan harian, cukup gunakan pelembab kulit kepala.",
            recommended_fade="Skin Taper",
            barber_notes="Pastikan garis hairline depan dicukur sangat presisi.",
        ),
    ],
    "SQUARE": [
        HairstyleRecommendation(
            id="buzz-cut",
            name="Buzz Cut Fade",
            tagline="Clean & Sharp",
            match_percentage=96,
            image_url="https://images.unsplash.com/photo-1506794778202-cad84cf45f1d?auto=format&fit=crop&w=500&q=80",
            description="Mempertegas rahang persegi maskulin.",
            styling_tips="Gunakan hair moisturizer.",
            recommended_fade="High Skin Fade",
            barber_notes="Line-up tajam di area pelipis.",
        ),
        HairstyleRecommendation(
            id="side-part",
            name="Classic Side Part",
            tagline="Timeless Executive",
            match_percentage=90,
            image_url="https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=500&q=80",
            description="Belahan samping elegan untuk profesional.",
            styling_tips="Sisir dengan pomade medium shine.",
            recommended_fade="Low Taper",
            barber_notes="Buat belahan rambut natural mengikuti arah pusaran rambut.",
        ),
    ],
}


def require_principal(authorization: Optional[str] = Header(default=None)) -> Principal:
    """Dependency yang mewajibkan token JWT valid.

    Semua endpoint yang memproses biometrik harus memakai ini.
    """
    try:
        secret = get_ai_secret()
    except JwtConfigurationError as error:
        raise HTTPException(status_code=503, detail=str(error)) from error

    token = extract_bearer_token(authorization)
    if token is None:
        raise HTTPException(
            status_code=401,
            detail="Token tidak ditemukan. Silakan masuk terlebih dahulu.",
            headers={"WWW-Authenticate": "Bearer"},
        )

    principal = verify_token(token, secret)
    if principal is None:
        raise HTTPException(
            status_code=401,
            detail="Token tidak valid atau sudah kedaluwarsa. Silakan masuk kembali.",
            headers={"WWW-Authenticate": "Bearer"},
        )
    return principal


@app.get("/api/ai/health")
def health_check() -> dict:
    # Hanya melaporkan status konfigurasi, tanpa membocorkan nilai secret.
    secret_configured = len(os.environ.get("AI_JWT_SECRET", "").encode("utf-8")) >= 32
    return {
        "status": "ONLINE",
        "model": "Blackstone-FaceVision-v2.1",
        "auth_configured": secret_configured,
        "max_upload_mb": MAX_UPLOAD_BYTES // (1024 * 1024),
        "timestamp": time.time(),
    }


async def _read_validated_image(file: UploadFile) -> Image.Image:
    """Baca upload dengan batas ukuran, tipe konten, dan dimensi."""
    if file.content_type and file.content_type.lower() not in ALLOWED_CONTENT_TYPES:
        await file.close()
        raise HTTPException(
            status_code=415,
            detail="Format gambar tidak didukung. Gunakan JPG, PNG, atau WebP.",
        )

    # Stream per-chunk agar file besar tidak dibaca utuh ke memori.
    total_bytes = 0
    buffer = bytearray()
    while True:
        chunk = await file.read(64 * 1024)
        if not chunk:
            break
        total_bytes += len(chunk)
        if total_bytes > MAX_UPLOAD_BYTES:
            await file.close()
            raise HTTPException(
                status_code=413,
                detail="Ukuran gambar melebihi batas 5 MB.",
            )
        buffer.extend(chunk)

    await file.close()

    if total_bytes == 0:
        raise HTTPException(status_code=400, detail="Berkas gambar kosong.")

    # Simpan payload sebelum buffer dikosongkan agar bisa dipakai ulang.
    payload = bytes(buffer)
    buffer.clear()

    try:
        # Proteksi decompression bomb sebelum decode penuh.
        Image.MAX_IMAGE_PIXELS = MAX_IMAGE_PIXELS
        probe = Image.open(io.BytesIO(payload))
        probe.verify()  # cek integritas header tanpa decode penuh
        probe.close()
    except UnidentifiedImageError as error:
        raise HTTPException(
            status_code=400, detail="Berkas bukan gambar yang valid."
        ) from error
    except (OSError, ValueError) as error:
        raise HTTPException(
            status_code=400, detail="Gambar rusak atau tidak dapat dibaca."
        ) from error

    # verify() menutup file internal, jadi decode ulang dari payload yang sama.
    try:
        image = Image.open(io.BytesIO(payload))
        image.load()
    except (OSError, ValueError) as error:
        raise HTTPException(
            status_code=400, detail="Gambar rusak atau tidak dapat dibaca."
        ) from error
    finally:
        payload = b""

    width, height = image.size
    if width < MIN_IMAGE_DIMENSION or height < MIN_IMAGE_DIMENSION:
        image.close()
        raise HTTPException(
            status_code=400,
            detail=(
                f"Resolusi gambar terlalu kecil. Minimal "
                f"{MIN_IMAGE_DIMENSION}x{MIN_IMAGE_DIMENSION} piksel."
            ),
        )

    return image


@app.post("/api/ai/scan-face", response_model=FaceScanResponse)
async def scan_face(
    file: UploadFile = File(...),
    principal: Principal = Depends(require_principal),
) -> FaceScanResponse:
    start_time = time.time()
    image = await _read_validated_image(file)

    try:
        width, height = image.size
        aspect_ratio = height / float(width) if width > 0 else 1.3

        # Placeholder heuristik. Integrasi FaceMesh/dlib dilakukan di tugas berikutnya.
        detected_shape = "OVAL"
        confidence = 0.94

        recommendations = STYLE_DATABASE.get(
            detected_shape, STYLE_DATABASE["OVAL"]
        )
        duration_ms = int((time.time() - start_time) * 1000)

        # Hanya metadata yang dicatat - tanpa isi gambar.
        print(
            f"[AI] scan_face user_id={principal.user_id} role={principal.role} "
            f"size={width}x{height} bytes<={MAX_UPLOAD_BYTES} took_ms={duration_ms}"
        )

        return FaceScanResponse(
            success=True,
            face_detected=True,
            face_shape=detected_shape,
            confidence=confidence,
            proportions={
                "aspect_ratio": round(aspect_ratio, 2),
                "forehead_to_jaw_ratio": 1.15,
                "cheekbone_width_index": 0.88,
                "jawline_angle_degrees": 128.5,
            },
            recommendations=recommendations,
            processing_time_ms=duration_ms,
        )
    finally:
        # Pastikan gambar dilepas dari memori setelah diproses.
        image.close()


@app.get("/api/ai/recommendations/{face_shape}", response_model=List[HairstyleRecommendation])
def get_recommendations(
    face_shape: str,
    principal: Principal = Depends(require_principal),
) -> List[HairstyleRecommendation]:
    shape_key = face_shape.upper()
    if shape_key not in STYLE_DATABASE:
        shape_key = "OVAL"
    return STYLE_DATABASE[shape_key]


if __name__ == "__main__":
    import uvicorn

    uvicorn.run("app:app", host="0.0.0.0", port=5000, reload=True)