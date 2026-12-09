import os
import re
from collections import OrderedDict
from threading import Lock
from typing import Optional

from google import genai

from core.errors import AppError
from knowledge_base import PORTFOLIO_CONTEXT, SYSTEM_INSTRUCTION

_CONTACT_TERMS = (
    "email",
    "gmail",
    "mail address",
    "email address",
    "contact",
    "reach ikram",
    "send ikram",
)

_PROFILE_LINK_PATTERN = (
    r"https://(?:github\.com/IkramYasinUot|"
    r"linkedin\.com/in/ikram-yasin-7b5965363)"
)

_DEFAULT_MODELS = (
    "gemini-2.5-flash-lite",
    "gemini-2.5-flash",
    "gemini-3.1-flash-lite",
)


class ChatService:
    """Handles AI portfolio Q&A with Gemini and bounded session state."""

    def __init__(self, max_sessions: int = 5000) -> None:
        self._max_sessions = max_sessions
        self._turns: OrderedDict[str, int] = OrderedDict()
        self._lock = Lock()
        self._client: Optional[genai.Client] = None
        self._client_key: Optional[str] = None

    def is_configured(self) -> bool:
        api_key = os.getenv("GEMINI_API_KEY", "").strip()
        return bool(api_key and api_key != "replace_with_your_private_key")

    def _get_client(self) -> genai.Client:
        api_key = os.getenv("GEMINI_API_KEY", "").strip()
        if not api_key or api_key == "replace_with_your_private_key":
            raise AppError(
                message="The AI assistant is not configured yet.",
                code="AI_NOT_CONFIGURED",
                status_code=503,
            )
        if self._client is None or self._client_key != api_key:
            self._client = genai.Client(
                api_key=api_key,
                http_options={"timeout": 30_000},
            )
            self._client_key = api_key
        return self._client

    def _next_turn_is_first(self, session_id: str) -> bool:
        with self._lock:
            turn = self._turns.get(session_id, 0)
            self._turns[session_id] = turn + 1
            self._turns.move_to_end(session_id)
            while len(self._turns) > self._max_sessions:
                self._turns.popitem(last=False)
            return turn == 0

    def ask(self, *, message: str, session_id: str) -> str:
        is_first_turn = self._next_turn_is_first(session_id)

        if self._is_email_or_contact_question(message):
            return self._contact_answer(is_first_turn)

        client = self._get_client()
        prompt = (
            f"PORTFOLIO INFORMATION:\n{PORTFOLIO_CONTEXT}\n\n"
            "CONVERSATION POSITION:\n"
            f"{'This is the first question. A greeting is allowed.' if is_first_turn else 'This is a follow-up question. Do not greet and answer directly.'}\n\n"
            f"VISITOR QUESTION:\n{message}"
        )

        configured_model = os.getenv("GEMINI_MODEL", "").strip()
        models = (
            (configured_model, *_DEFAULT_MODELS)
            if configured_model
            else _DEFAULT_MODELS
        )

        last_error: Optional[Exception] = None
        for model in dict.fromkeys(models):
            try:
                response = client.models.generate_content(
                    model=model,
                    contents=prompt,
                    config={"system_instruction": SYSTEM_INSTRUCTION},
                )
                answer = getattr(response, "text", None)
                if answer:
                    clean_answer = self._deduplicate_profile_links(answer)
                    if not is_first_turn:
                        clean_answer = self._strip_leading_greeting(clean_answer)
                    return clean_answer
            except Exception as error:
                last_error = error
                print(f"Gemini model {model} failed: {error}")

        if last_error is not None:
            print(f"Gemini request failed: {last_error}")
        raise AppError(
            message="The AI service is temporarily unavailable. Please try again.",
            code="AI_UNAVAILABLE",
            status_code=502,
        )

    @staticmethod
    def _is_email_or_contact_question(question: str) -> bool:
        normalized = question.lower()
        return any(term in normalized for term in _CONTACT_TERMS)

    @staticmethod
    def _contact_answer(is_first_turn: bool) -> str:
        if is_first_turn:
            return (
                "You can contact Ikram directly from the Contact tab using the "
                "message form, or reach him via his Email, GitHub, and LinkedIn "
                "cards on that page."
            )
        return (
            "Open the Contact tab and submit the message form, or use the Email "
            "and LinkedIn cards there to reach Ikram."
        )

    @staticmethod
    def _deduplicate_profile_links(answer: str) -> str:
        seen: set[str] = set()
        output: list[str] = []

        for line in answer.splitlines():
            urls = re.findall(_PROFILE_LINK_PATTERN, line)
            if urls and all(url in seen for url in urls):
                continue

            def keep_first(match: re.Match[str]) -> str:
                url = match.group(0)
                if url in seen:
                    return ""
                seen.add(url)
                return url

            output.append(re.sub(_PROFILE_LINK_PATTERN, keep_first, line))

        return "\n".join(output)

    @staticmethod
    def _strip_leading_greeting(answer: str) -> str:
        stripped = answer.strip()
        if not stripped:
            return stripped

        paragraph = stripped.split("\n\n", 1)
        first = paragraph[0].strip()
        if first.lower().startswith(("hello", "hi")):
            if len(paragraph) == 2:
                return paragraph[1].strip()

            greeting_match = re.match(
                r"^(?:(?:Hello|Hi)!?\s*)"
                r"(?:I(?:'m| am)\s+[^.!?]*[.!?]\s*)?",
                stripped,
                flags=re.I,
            )
            if greeting_match:
                remaining = stripped[greeting_match.end():].strip()
                if remaining:
                    return remaining
        return stripped
