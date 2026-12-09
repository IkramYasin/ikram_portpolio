import hmac
import os
from typing import Optional

from google.auth.transport import requests as google_requests
from google.oauth2 import id_token as google_id_token

from core.errors import AppError

_HTTP_ADAPTER = google_requests.Request()


def verify_admin_credentials(
    *,
    authorization: Optional[str],
    x_admin_token: Optional[str],
) -> None:
    """Authorize admin requests via Firebase Bearer ID token or X-Admin-Token."""
    if authorization and authorization.lower().startswith("bearer "):
        token = authorization[7:].strip()
        if not token:
            raise AppError(
                message="Bearer token is empty.",
                code="UNAUTHORIZED",
                status_code=401,
            )
        project_id = os.getenv("FIREBASE_PROJECT_ID", "ikram-portpolio").strip()
        admin_email = os.getenv(
            "ADMIN_EMAIL",
            "ikramyaseenbaloch64@gmail.com",
        ).strip().lower()
        try:
            claims = google_id_token.verify_firebase_token(
                token,
                _HTTP_ADAPTER,
                audience=project_id,
            )
        except Exception as exc:
            raise AppError(
                message=f"Invalid or expired session token: {exc}",
                code="UNAUTHORIZED",
                status_code=401,
            ) from exc

        token_email = str(claims.get("email", "")).strip().lower()
        if token_email != admin_email:
            raise AppError(
                message="This account is not authorized to view admin messages.",
                code="FORBIDDEN",
                status_code=403,
            )
        return

    expected = os.getenv("ADMIN_API_TOKEN", "").strip()
    if not x_admin_token:
        raise AppError(
            message="Authentication token is required.",
            code="UNAUTHORIZED",
            status_code=401,
        )
    if not expected:
        raise AppError(
            message="Admin token auth is not configured on the server.",
            code="ADMIN_TOKEN_NOT_CONFIGURED",
            status_code=503,
        )
    if not hmac.compare_digest(x_admin_token, expected):
        raise AppError(
            message="Invalid admin credentials.",
            code="FORBIDDEN",
            status_code=403,
        )
