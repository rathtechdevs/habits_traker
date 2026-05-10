"""
NeuroHabit AI OS — Memory Engine
Manages short-term conversation memory with automatic summarization
to prevent unbounded context growth.
"""

import json
import os
from datetime import datetime
from config import MAX_CONTEXT_MESSAGES
from logger import get_logger

log = get_logger("MEMORY")

MEMORY_FILE = os.path.join(os.path.dirname(__file__), "memory_store.json")


class MemoryEngine:
    """Provides rolling conversation memory with persistence."""

    def __init__(self):
        self._sessions: dict[str, list[dict]] = {}
        self._active_session: str = ""
        self._load()

    # ── Session management ─────────────────────────────
    def start_session(self, model_key: str):
        """Begin a new conversation session for a model."""
        session_id = f"{model_key}_{datetime.now().strftime('%Y%m%d_%H%M%S')}"
        self._active_session = session_id
        self._sessions[session_id] = []
        log.info(f"New session: {session_id}")
        return session_id

    def get_active_messages(self) -> list[dict]:
        """Return the message history of the current session."""
        return self._sessions.get(self._active_session, [])

    def add_message(self, role: str, content: str):
        """Add a message to the active session, trimming to window size."""
        if not self._active_session:
            self.start_session("default")

        messages = self._sessions.setdefault(self._active_session, [])
        messages.append({
            "role": role,
            "content": content,
            "timestamp": datetime.now().isoformat(),
        })

        # Trim to rolling window
        if len(messages) > MAX_CONTEXT_MESSAGES:
            # Keep system context summary + latest messages
            overflow = messages[:-MAX_CONTEXT_MESSAGES]
            summary = self._summarize(overflow)
            self._sessions[self._active_session] = [
                {"role": "system", "content": f"[Previous context summary]: {summary}"}
            ] + messages[-MAX_CONTEXT_MESSAGES:]

        self._save()

    def clear_session(self):
        """Clear the active session history."""
        if self._active_session in self._sessions:
            self._sessions[self._active_session] = []
            self._save()
        log.info("Session cleared.")

    def get_recent_summary(self) -> str:
        """Return a brief summary of the current session for context injection."""
        messages = self.get_active_messages()
        if not messages:
            return "No conversation history."

        user_msgs = [m["content"] for m in messages if m["role"] == "user"][-3:]
        return f"Recent topics: {'; '.join(user_msgs)}"

    # ── Persistence ────────────────────────────────────
    def _save(self):
        try:
            # Only persist last 5 sessions to avoid unbounded growth
            keys = list(self._sessions.keys())
            if len(keys) > 5:
                for old_key in keys[:-5]:
                    del self._sessions[old_key]

            with open(MEMORY_FILE, "w") as f:
                json.dump({
                    "active": self._active_session,
                    "sessions": {k: v for k, v in self._sessions.items()},
                }, f, indent=2)
        except Exception as e:
            log.error(f"Save failed: {e}")

    def _load(self):
        try:
            if os.path.exists(MEMORY_FILE):
                with open(MEMORY_FILE, "r") as f:
                    data = json.load(f)
                self._active_session = data.get("active", "")
                self._sessions = data.get("sessions", {})
                log.info(f"Loaded {len(self._sessions)} sessions from disk.")
        except Exception as e:
            log.warning(f"Load failed, starting fresh: {e}")

    @staticmethod
    def _summarize(messages: list[dict]) -> str:
        """Create a compact summary of overflow messages."""
        topics = []
        for m in messages:
            if m.get("role") == "user":
                content = m.get("content", "")[:50]
                topics.append(content)
        return f"User discussed: {', '.join(topics[-5:])}" if topics else "General conversation."
