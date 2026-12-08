"""Verifikasi JWT untuk endpoint AI.

Token diterbitkan oleh backend Spring Boot (JwtService) memakai HS256.
Implementasi di sini sengaja mengikuti algoritma yang sama agar token
dari aplikasi Flutter bisa diverifikasi tanpa memanggil Spring Boot.
"""

from __future__ import annotations

import base64
import hashlib
import hmac
import json
import os
import time
from dataclasses import dataclass
from typing import Optional

ALGORITHM = "HS256"
VALID_ROLES = ("ROLE_CUSTOMER", "ROLE_BARBER", "ROLE_ADMIN")
_TOKEN_CACHE_TTL_SECONDS = 30.0
_MAX_TOKEN_CACHE_SIZE = 4096
_token_cache: dict[str, tuple[Principal, float, float]] = {}


class JwtConfigurationError(RuntimeError):
    """AI_SECRET tidak dikonfigurasi dengan benar."""


@dataclass(frozen=True)
class Principal:
    user_id: int
    role: str


def _b64url_decode(segment: str) -> bytes:
    padding = "=" * (-len(segment) % 4)
    return base64.urlsafe_b64decode(segment + padding)


def verify_token(token: str, secret: str) -> Optional[Principal]:
    """Verifikasi signature, masa berlaku, dan role. None bila tidak valid."""
    if not token or not secret:
        return None

    now = time.time()
    cache_key = hashlib.sha256(f"{secret}:{token}".encode("utf-8")).hexdigest()
    cached = _token_cache.get(cache_key)
    if cached is not None:
        principal, exp, cache_until = cached
        if now < cache_until and now < exp:
            return principal
        _token_cache.pop(cache_key, None)

    parts = token.split(".")
    if len(parts) != 3:
        return None

    header_segment, payload_segment, signature_segment = parts
    unsigned = f"{header_segment}.{payload_segment}"

    try:
        header = json.loads(_b64url_decode(header_segment))
    except (ValueError, json.JSONDecodeError):
        return None

    # Tolak algoritma lain (mis. "none") untuk mencegah token dipalsukan.
    if header.get("alg") != ALGORITHM:
        return None

    try:
        provided_signature = _b64url_decode(signature_segment)
    except (ValueError, TypeError):
        return None

    expected_signature = hmac.new(
        secret.encode("utf-8"), unsigned.encode("ascii"), hashlib.sha256
    ).digest()

    # Perbandingan waktu konstan agar tidak bocor lewat timing attack.
    if not hmac.compare_digest(expected_signature, provided_signature):
        return None

    try:
        payload = json.loads(_b64url_decode(payload_segment))
    except (ValueError, json.JSONDecodeError):
        return None

    expires_at = payload.get("exp")
    if not isinstance(expires_at, (int, float)):
        return None
    if expires_at <= now:
        return None

    subject = payload.get("sub")
    role = payload.get("role")
    if subject is None or role not in VALID_ROLES:
        return None

    try:
        user_id = int(subject)
    except (TypeError, ValueError):
        return None

    principal = Principal(user_id=user_id, role=role)
    if len(_token_cache) >= _MAX_TOKEN_CACHE_SIZE:
        _token_cache.clear()
    _token_cache[cache_key] = (principal, float(expires_at), now + _TOKEN_CACHE_TTL_SECONDS)
    return principal


def get_ai_secret() -> str:
    """Baca secret dari environment (AI_JWT_SECRET atau JWT_SECRET). Wajib >= 32 karakter."""
    secret = os.environ.get("AI_JWT_SECRET") or os.environ.get("JWT_SECRET", "")
    if len(secret.encode("utf-8")) < 32:
        raise JwtConfigurationError(
            "AI_JWT_SECRET must contain at least 32 characters and match JWT_SECRET."
        )
    return secret


def extract_bearer_token(authorization_header: Optional[str]) -> Optional[str]:
    if not authorization_header:
        return None
    parts = authorization_header.split(None, 1)
    if len(parts) != 2 or parts[0].lower() != "bearer":
        return None
    return parts[1].strip() or None