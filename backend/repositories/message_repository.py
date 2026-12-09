import os
import sqlite3
from datetime import datetime, timezone
from pathlib import Path
from threading import Lock
from typing import Optional

from models.schemas import ContactMessageOut


class MessageRepository:
    """SQLite persistence layer for visitor contact messages."""

    def __init__(self, db_path: Optional[str] = None) -> None:
        self._lock = Lock()
        self._db_path = self._resolve_db_path(db_path)
        self._init_schema()

    @staticmethod
    def _resolve_db_path(explicit_path: Optional[str]) -> Path:
        configured = explicit_path or os.getenv("DATABASE_PATH", "").strip()
        if configured:
            target = Path(configured)
            target.parent.mkdir(parents=True, exist_ok=True)
            return target

        default_path = Path(__file__).resolve().parent.parent / "data" / "portfolio.db"
        try:
            default_path.parent.mkdir(parents=True, exist_ok=True)
            test_file = default_path.parent / ".write_check"
            test_file.touch()
            test_file.unlink()
            return default_path
        except OSError:
            # Serverless hosts (e.g., Vercel) mount the code directory read-only.
            fallback = Path("/tmp/ikram_portfolio.db")
            fallback.parent.mkdir(parents=True, exist_ok=True)
            return fallback

    def _connect(self) -> sqlite3.Connection:
        conn = sqlite3.connect(self._db_path, check_same_thread=False)
        conn.row_factory = sqlite3.Row
        return conn

    def _init_schema(self) -> None:
        with self._lock, self._connect() as conn:
            conn.execute(
                """
                CREATE TABLE IF NOT EXISTS contact_messages (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    name TEXT NOT NULL,
                    email TEXT NOT NULL,
                    subject TEXT NOT NULL DEFAULT '',
                    message TEXT NOT NULL,
                    created_at TEXT NOT NULL,
                    is_read INTEGER NOT NULL DEFAULT 0
                )
                """
            )
            conn.commit()

    def create(
        self,
        *,
        name: str,
        email: str,
        subject: str,
        message: str,
    ) -> ContactMessageOut:
        created_at = datetime.now(timezone.utc).isoformat()
        with self._lock, self._connect() as conn:
            cursor = conn.execute(
                """
                INSERT INTO contact_messages (name, email, subject, message, created_at, is_read)
                VALUES (?, ?, ?, ?, ?, 0)
                """,
                (name, email, subject, message, created_at),
            )
            conn.commit()
            message_id = int(cursor.lastrowid)
        return ContactMessageOut(
            id=message_id,
            name=name,
            email=email,
            subject=subject,
            message=message,
            created_at=created_at,
            is_read=False,
        )

    def list_paginated(
        self,
        *,
        page: int,
        page_size: int,
    ) -> tuple[list[ContactMessageOut], int]:
        offset = (page - 1) * page_size
        with self._lock, self._connect() as conn:
            total_row = conn.execute(
                "SELECT COUNT(*) AS total FROM contact_messages"
            ).fetchone()
            total = int(total_row["total"]) if total_row else 0

            rows = conn.execute(
                """
                SELECT id, name, email, subject, message, created_at, is_read
                FROM contact_messages
                ORDER BY id DESC
                LIMIT ? OFFSET ?
                """,
                (page_size, offset),
            ).fetchall()

        items = [
            ContactMessageOut(
                id=int(row["id"]),
                name=row["name"],
                email=row["email"],
                subject=row["subject"],
                message=row["message"],
                created_at=row["created_at"],
                is_read=bool(row["is_read"]),
            )
            for row in rows
        ]
        return items, total

    def update_read_status(self, message_id: int, is_read: bool) -> bool:
        with self._lock, self._connect() as conn:
            cursor = conn.execute(
                "UPDATE contact_messages SET is_read = ? WHERE id = ?",
                (1 if is_read else 0, message_id),
            )
            conn.commit()
            return cursor.rowcount > 0

    def delete(self, message_id: int) -> bool:
        with self._lock, self._connect() as conn:
            cursor = conn.execute(
                "DELETE FROM contact_messages WHERE id = ?",
                (message_id,),
            )
            conn.commit()
            return cursor.rowcount > 0
