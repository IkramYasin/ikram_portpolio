import re
from typing import Optional

from pydantic import BaseModel, Field, field_validator

_EMAIL_RE = re.compile(r"^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$")
_SESSION_ID_RE = re.compile(r"^[A-Za-z0-9_-]{1,100}$")


def _clean_text(value: str) -> str:
    return re.sub(r"[\x00-\x08\x0b\x0c\x0e-\x1f\x7f]", "", value).strip()


class ErrorResponse(BaseModel):
    error: str
    code: str


class HealthResponse(BaseModel):
    status: str
    service: str
    ai_configured: bool


class ChatRequest(BaseModel):
    message: str = Field(min_length=1, max_length=500)
    session_id: str = Field(default="anonymous", min_length=1, max_length=100)

    @field_validator("message")
    @classmethod
    def validate_message(cls, value: str) -> str:
        cleaned = _clean_text(value)
        if not cleaned:
            raise ValueError("Please enter a question.")
        return cleaned

    @field_validator("session_id")
    @classmethod
    def validate_session_id(cls, value: str) -> str:
        cleaned = value.strip()
        if not _SESSION_ID_RE.match(cleaned):
            raise ValueError("Invalid session_id format.")
        return cleaned


class ChatResponse(BaseModel):
    reply: str


class ContactRequest(BaseModel):
    name: str = Field(min_length=2, max_length=100)
    email: str = Field(min_length=5, max_length=150)
    subject: str = Field(default="", max_length=150)
    message: str = Field(min_length=5, max_length=2000)

    @field_validator("name")
    @classmethod
    def validate_name(cls, value: str) -> str:
        cleaned = _clean_text(value)
        if len(cleaned) < 2:
            raise ValueError("Name must be at least 2 characters.")
        return cleaned

    @field_validator("email")
    @classmethod
    def validate_email(cls, value: str) -> str:
        cleaned = _clean_text(value).lower()
        if not _EMAIL_RE.match(cleaned):
            raise ValueError("Please enter a valid email address.")
        return cleaned

    @field_validator("subject")
    @classmethod
    def validate_subject(cls, value: Optional[str]) -> str:
        return _clean_text(value or "")

    @field_validator("message")
    @classmethod
    def validate_message(cls, value: str) -> str:
        cleaned = _clean_text(value)
        if len(cleaned) < 5:
            raise ValueError("Message must be at least 5 characters.")
        return cleaned


class ContactMessageOut(BaseModel):
    id: int
    name: str
    email: str
    subject: str
    message: str
    created_at: str
    is_read: bool


class ContactCreateResponse(BaseModel):
    status: str
    message_id: int
    created_at: str


class MessageReadUpdate(BaseModel):
    is_read: bool


class PaginatedMessagesResponse(BaseModel):
    items: list[ContactMessageOut]
    page: int
    page_size: int
    total: int
