import os
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from fastapi.testclient import TestClient

BACKEND_DIR = str(Path(__file__).resolve().parent.parent)
if BACKEND_DIR not in sys.path:
    sys.path.insert(0, BACKEND_DIR)

from main import create_app  # noqa: E402


class PortfolioApiTests(unittest.TestCase):
    def setUp(self) -> None:
        self._tmp_dir = tempfile.TemporaryDirectory()
        self._db_path = os.path.join(self._tmp_dir.name, "test_portfolio.db")
        self._orig_admin_token = os.environ.get("ADMIN_API_TOKEN")
        self._orig_gemini_key = os.environ.get("GEMINI_API_KEY")
        os.environ["ADMIN_API_TOKEN"] = "test-admin-secret"
        os.environ["GEMINI_API_KEY"] = "replace_with_your_private_key"
        self.app = create_app(
            db_path=self._db_path,
            chat_rate_limit=5,
            contact_rate_limit=5,
        )
        self.client = TestClient(self.app)

    def tearDown(self) -> None:
        if self._orig_admin_token is None:
            os.environ.pop("ADMIN_API_TOKEN", None)
        else:
            os.environ["ADMIN_API_TOKEN"] = self._orig_admin_token
        if self._orig_gemini_key is None:
            os.environ.pop("GEMINI_API_KEY", None)
        else:
            os.environ["GEMINI_API_KEY"] = self._orig_gemini_key
        self._tmp_dir.cleanup()

    def test_health(self) -> None:
        res = self.client.get("/api/health")
        self.assertEqual(res.status_code, 200)
        body = res.json()
        self.assertEqual(body["status"], "ok")
        self.assertFalse(body["ai_configured"])

    def test_chat_contact_shortcut_and_validation(self) -> None:
        bad = self.client.post("/api/chat", json={"message": "   "})
        self.assertEqual(bad.status_code, 422)
        self.assertEqual(bad.json()["code"], "VALIDATION_ERROR")

        res = self.client.post(
            "/api/chat",
            json={"message": "How can I contact Ikram?", "session_id": "s_1"},
        )
        self.assertEqual(res.status_code, 200)
        self.assertIn("Contact tab", res.json()["reply"])

    def test_chat_missing_api_key_returns_standardized_503(self) -> None:
        res = self.client.post(
            "/api/chat",
            json={"message": "What projects has Ikram built?", "session_id": "s_2"},
        )
        self.assertEqual(res.status_code, 503)
        self.assertEqual(res.json()["code"], "AI_NOT_CONFIGURED")
        self.assertIn("error", res.json())

    def test_contact_submit_list_paginate_update_and_delete(self) -> None:
        bad_email = self.client.post(
            "/api/contact",
            json={
                "name": "Amina",
                "email": "not-an-email",
                "subject": "Hello",
                "message": "Interested in collaborating.",
            },
        )
        self.assertEqual(bad_email.status_code, 422)
        self.assertEqual(bad_email.json()["code"], "VALIDATION_ERROR")

        for idx in range(3):
            created = self.client.post(
                "/api/contact",
                json={
                    "name": f"Visitor {idx}",
                    "email": f"visitor{idx}@example.com",
                    "subject": f"Subject {idx}",
                    "message": "Would love to collaborate on a Flutter project.",
                },
            )
            self.assertEqual(created.status_code, 201)
            self.assertEqual(created.json()["status"], "received")

        unauth = self.client.get("/api/contact/messages")
        self.assertEqual(unauth.status_code, 401)
        self.assertEqual(unauth.json()["code"], "UNAUTHORIZED")

        forbidden = self.client.get(
            "/api/contact/messages",
            headers={"X-Admin-Token": "wrong"},
        )
        self.assertEqual(forbidden.status_code, 403)
        self.assertEqual(forbidden.json()["code"], "FORBIDDEN")

        page1 = self.client.get(
            "/api/contact/messages?page=1&page_size=2",
            headers={"X-Admin-Token": "test-admin-secret"},
        )
        self.assertEqual(page1.status_code, 200)
        data1 = page1.json()
        self.assertEqual(data1["total"], 3)
        self.assertEqual(len(data1["items"]), 2)
        first_id = data1["items"][0]["id"]

        patched = self.client.patch(
            f"/api/contact/messages/{first_id}",
            headers={"X-Admin-Token": "test-admin-secret"},
            json={"is_read": True},
        )
        self.assertEqual(patched.status_code, 200)
        self.assertTrue(patched.json()["is_read"])

        deleted = self.client.delete(
            f"/api/contact/messages/{first_id}",
            headers={"X-Admin-Token": "test-admin-secret"},
        )
        self.assertEqual(deleted.status_code, 200)

        missing = self.client.delete(
            f"/api/contact/messages/{first_id}",
            headers={"X-Admin-Token": "test-admin-secret"},
        )
        self.assertEqual(missing.status_code, 404)
        self.assertEqual(missing.json()["code"], "MESSAGE_NOT_FOUND")

    def test_firebase_bearer_auth_for_admin_messages(self) -> None:
        with patch(
            "services.auth_service.google_id_token.verify_firebase_token",
            return_value={"email": "other@example.com"},
        ):
            forbidden = self.client.get(
                "/api/contact/messages",
                headers={"Authorization": "Bearer fake-token"},
            )
            self.assertEqual(forbidden.status_code, 403)
            self.assertEqual(forbidden.json()["code"], "FORBIDDEN")

        with patch(
            "services.auth_service.google_id_token.verify_firebase_token",
            return_value={"email": "ikramyaseenbaloch64@gmail.com"},
        ):
            ok = self.client.get(
                "/api/contact/messages",
                headers={"Authorization": "Bearer valid-admin-token"},
            )
            self.assertEqual(ok.status_code, 200)
            self.assertEqual(ok.json()["items"], [])

    def test_vercel_entrypoint_imports_app(self) -> None:
        root_dir = str(Path(__file__).resolve().parent.parent.parent)
        if root_dir not in sys.path:
            sys.path.insert(0, root_dir)
        from api.index import app as vercel_app  # noqa: E402

        self.assertEqual(vercel_app.title, "Ikram Portfolio API")


if __name__ == "__main__":
    unittest.main()
