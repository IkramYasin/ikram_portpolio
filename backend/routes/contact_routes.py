from typing import Optional

from fastapi import APIRouter, Depends, Header, Query

from models.schemas import (
    ContactCreateResponse,
    ContactRequest,
    ErrorResponse,
    MessageReadUpdate,
    PaginatedMessagesResponse,
)
from routes.chat_routes import client_ip
from services.auth_service import verify_admin_credentials
from services.contact_service import ContactService
from services.rate_limiter import RateLimiter


def require_admin_auth(
    authorization: Optional[str] = Header(default=None, alias="Authorization"),
    x_admin_token: Optional[str] = Header(default=None, alias="X-Admin-Token"),
) -> None:
    verify_admin_credentials(
        authorization=authorization,
        x_admin_token=x_admin_token,
    )


def create_contact_router(
    contact_service: ContactService,
    rate_limiter: RateLimiter,
) -> APIRouter:
    router = APIRouter(prefix="/api", tags=["contact"])

    @router.post(
        "/contact",
        status_code=201,
        response_model=ContactCreateResponse,
        responses={
            400: {"model": ErrorResponse},
            422: {"model": ErrorResponse},
            429: {"model": ErrorResponse},
        },
    )
    def submit_contact_message(
        payload: ContactRequest,
        ip: str = Depends(client_ip),
    ) -> ContactCreateResponse:
        rate_limiter.check(f"contact:{ip}")
        return contact_service.submit_message(payload)

    @router.get(
        "/contact/messages",
        response_model=PaginatedMessagesResponse,
        dependencies=[Depends(require_admin_auth)],
        responses={
            401: {"model": ErrorResponse},
            403: {"model": ErrorResponse},
            503: {"model": ErrorResponse},
        },
    )
    def list_contact_messages(
        page: int = Query(default=1, ge=1, le=1000),
        page_size: int = Query(default=20, ge=1, le=100),
    ) -> PaginatedMessagesResponse:
        return contact_service.list_messages(page=page, page_size=page_size)

    @router.patch(
        "/contact/messages/{message_id}",
        dependencies=[Depends(require_admin_auth)],
        responses={
            401: {"model": ErrorResponse},
            403: {"model": ErrorResponse},
            404: {"model": ErrorResponse},
        },
    )
    def update_message_status(
        message_id: int,
        payload: MessageReadUpdate,
    ) -> dict[str, object]:
        return contact_service.mark_message_read(message_id, payload.is_read)

    @router.delete(
        "/contact/messages/{message_id}",
        dependencies=[Depends(require_admin_auth)],
        responses={
            401: {"model": ErrorResponse},
            403: {"model": ErrorResponse},
            404: {"model": ErrorResponse},
        },
    )
    def delete_contact_message(message_id: int) -> dict[str, object]:
        return contact_service.delete_message(message_id)

    return router
