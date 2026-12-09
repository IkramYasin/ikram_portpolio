import os
from pathlib import Path
from typing import Optional

import uvicorn
from dotenv import load_dotenv
from fastapi import FastAPI, HTTPException, Request
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from core.errors import AppError
from models.schemas import ErrorResponse, HealthResponse
from repositories.message_repository import MessageRepository
from routes.chat_routes import create_chat_router
from routes.contact_routes import create_contact_router
from services.chat_service import ChatService
from services.contact_service import ContactService
from services.rate_limiter import RateLimiter

load_dotenv(dotenv_path=Path(__file__).with_name(".env"))


def create_app(
    *,
    db_path: Optional[str] = None,
    chat_rate_limit: int = 10,
    contact_rate_limit: int = 5,
) -> FastAPI:
    application = FastAPI(title="Ikram Portfolio API", version="1.2.0")

    allowed_origins = [
        origin.strip()
        for origin in os.getenv("ALLOWED_ORIGINS", "").split(",")
        if origin.strip()
    ]
    allowed_origins.extend([
        "https://ikram-portpolio.web.app",
        "https://ikram-portpolio.firebaseapp.com",
        "https://ikramyasin.dev",
        "https://www.ikramyasin.dev",
    ])

    application.add_middleware(
        CORSMiddleware,
        allow_origins=allowed_origins,
        allow_origin_regex=(
            r"(http://(localhost|127\.0\.0\.1)(:\d+)?|"
            r"https://[a-z0-9-]+\.(app\.github\.dev|github\.dev|githubpreview\.dev))"
        ),
        allow_credentials=False,
        allow_methods=["GET", "POST", "PATCH", "DELETE", "OPTIONS"],
        allow_headers=["Content-Type", "Authorization", "X-Admin-Token"],
    )

    chat_service = ChatService()
    chat_limiter = RateLimiter(max_requests=chat_rate_limit, window_seconds=60)
    contact_limiter = RateLimiter(max_requests=contact_rate_limit, window_seconds=60)
    message_repo = MessageRepository(db_path=db_path)
    contact_service = ContactService(repository=message_repo)

    @application.exception_handler(AppError)
    async def handle_app_error(_: Request, exc: AppError) -> JSONResponse:
        body = ErrorResponse(error=exc.message, code=exc.code).model_dump()
        return JSONResponse(status_code=exc.status_code, content=body)

    @application.exception_handler(RequestValidationError)
    async def handle_validation_error(
        _: Request,
        exc: RequestValidationError,
    ) -> JSONResponse:
        first = exc.errors()[0] if exc.errors() else {}
        msg = str(first.get("msg", "Invalid request input.")).removeprefix("Value error, ")
        body = ErrorResponse(error=msg, code="VALIDATION_ERROR").model_dump()
        return JSONResponse(status_code=422, content=body)

    @application.exception_handler(HTTPException)
    async def handle_http_error(_: Request, exc: HTTPException) -> JSONResponse:
        message = exc.detail if isinstance(exc.detail, str) else "Request failed."
        body = ErrorResponse(error=message, code=f"HTTP_{exc.status_code}").model_dump()
        return JSONResponse(status_code=exc.status_code, content=body)

    @application.exception_handler(Exception)
    async def handle_unexpected_error(_: Request, exc: Exception) -> JSONResponse:
        print(f"Unhandled backend error: {exc}")
        body = ErrorResponse(
            error="An unexpected server error occurred.",
            code="INTERNAL_ERROR",
        ).model_dump()
        return JSONResponse(status_code=500, content=body)

    @application.get("/api/health", response_model=HealthResponse, tags=["health"])
    def health() -> HealthResponse:
        return HealthResponse(
            status="ok",
            service="Ikram Portfolio API",
            ai_configured=chat_service.is_configured(),
        )

    application.include_router(create_chat_router(chat_service, chat_limiter))
    application.include_router(create_contact_router(contact_service, contact_limiter))

    return application


app = create_app()

if __name__ == "__main__":
    uvicorn.run(app, host="127.0.0.1", port=8000)