from typing import Any


class AppError(Exception):
    """Domain error translated to standardized JSON {error, code} responses."""

    def __init__(
        self,
        message: str,
        code: str,
        status_code: int = 400,
        details: Any = None,
    ) -> None:
        super().__init__(message)
        self.message = message
        self.code = code
        self.status_code = status_code
        self.details = details
