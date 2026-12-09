from core.errors import AppError
from models.schemas import (
    ContactCreateResponse,
    ContactRequest,
    PaginatedMessagesResponse,
)
from repositories.message_repository import MessageRepository


class ContactService:
    """Business logic for visitor contact messages and admin inbox actions."""

    def __init__(self, repository: MessageRepository) -> None:
        self._repository = repository

    def submit_message(self, payload: ContactRequest) -> ContactCreateResponse:
        created = self._repository.create(
            name=payload.name,
            email=payload.email,
            subject=payload.subject or "Portfolio Inquiry",
            message=payload.message,
        )
        return ContactCreateResponse(
            status="received",
            message_id=created.id,
            created_at=created.created_at,
        )

    def list_messages(
        self,
        *,
        page: int,
        page_size: int,
    ) -> PaginatedMessagesResponse:
        items, total = self._repository.list_paginated(
            page=page,
            page_size=page_size,
        )
        return PaginatedMessagesResponse(
            items=items,
            page=page,
            page_size=page_size,
            total=total,
        )

    def mark_message_read(self, message_id: int, is_read: bool) -> dict[str, object]:
        updated = self._repository.update_read_status(message_id, is_read)
        if not updated:
            raise AppError(
                message="Message not found.",
                code="MESSAGE_NOT_FOUND",
                status_code=404,
            )
        return {"status": "updated", "id": message_id, "is_read": is_read}

    def delete_message(self, message_id: int) -> dict[str, object]:
        deleted = self._repository.delete(message_id)
        if not deleted:
            raise AppError(
                message="Message not found.",
                code="MESSAGE_NOT_FOUND",
                status_code=404,
            )
        return {"status": "deleted", "id": message_id}
