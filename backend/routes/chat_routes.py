from fastapi import APIRouter, Depends, Request

from models.schemas import ChatRequest, ChatResponse, ErrorResponse
from services.chat_service import ChatService
from services.rate_limiter import RateLimiter


def client_ip(request: Request) -> str:
    forwarded = request.headers.get("x-forwarded-for", "")
    if forwarded:
        return forwarded.split(",")[0].strip()
    return request.client.host if request.client else "unknown"


def create_chat_router(
    chat_service: ChatService,
    rate_limiter: RateLimiter,
) -> APIRouter:
    router = APIRouter(prefix="/api", tags=["chat"])

    @router.post(
        "/chat",
        response_model=ChatResponse,
        responses={
            400: {"model": ErrorResponse},
            429: {"model": ErrorResponse},
            502: {"model": ErrorResponse},
            503: {"model": ErrorResponse},
        },
    )
    def chat(
        payload: ChatRequest,
        ip: str = Depends(client_ip),
    ) -> ChatResponse:
        rate_limiter.check(ip)
        reply = chat_service.ask(
            message=payload.message,
            session_id=payload.session_id,
        )
        return ChatResponse(reply=reply)

    return router
