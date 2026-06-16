import logging
from collections import deque
from datetime import datetime

logger = logging.getLogger(__name__)

MAX_HISTORY = 20
MAX_SESSION_AGE_MINUTES = 60


class ConversationMemory:
    """In-memory conversation store per session."""

    def __init__(self):
        self._sessions: dict[str, deque] = {}
        self._timestamps: dict[str, datetime] = {}

    def get_history(self, session_id: str) -> list[dict]:
        self._cleanup_expired()
        if session_id not in self._sessions:
            return []
        return list(self._sessions[session_id])

    def add_message(self, session_id: str, role: str, content: str):
        self._cleanup_expired()

        if session_id not in self._sessions:
            self._sessions[session_id] = deque(maxlen=MAX_HISTORY)
            self._timestamps[session_id] = datetime.utcnow()

        self._sessions[session_id].append({
            "role": role,
            "content": content,
            "timestamp": datetime.utcnow().isoformat(),
        })
        self._timestamps[session_id] = datetime.utcnow()

    def clear(self, session_id: str):
        self._sessions.pop(session_id, None)
        self._timestamps.pop(session_id, None)

    def _cleanup_expired(self):
        now = datetime.utcnow()
        expired = [
            sid
            for sid, ts in self._timestamps.items()
            if (now - ts).total_seconds() > MAX_SESSION_AGE_MINUTES * 60
        ]
        for sid in expired:
            self._sessions.pop(sid, None)
            self._timestamps.pop(sid, None)


memory = ConversationMemory()


def format_history_for_prompt(history: list[dict]) -> str:
    if not history:
        return ""

    lines = []
    for msg in history[-6:]:
        role = "Human" if msg["role"] == "user" else "Assistant"
        lines.append(f"{role}: {msg['content']}")

    return "\n".join(lines)
