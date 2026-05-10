"""
NeuroHabit AI OS — Global State Machine
Tracks the entire system lifecycle as a single, thread-safe enum.
"""

import threading
from enum import Enum
from logger import get_logger

log = get_logger("STATE")


class SystemState(str, Enum):
    OFFLINE              = "offline"
    INITIALIZING         = "initializing"
    IDLE                 = "idle"
    LOW_POWER_LISTENING  = "low_power_listening"
    WAKE_WORD_DETECTED   = "wake_word_detected"
    ACTIVATING_AI        = "activating_ai"
    LISTENING            = "listening"
    THINKING             = "thinking"
    STREAMING_RESPONSE   = "streaming_response"
    SPEAKING             = "speaking"
    COOLDOWN             = "cooldown"
    ERROR                = "error"


class StateManager:
    """Thread-safe singleton that holds the current system state and active model."""

    _instance = None
    _lock = threading.Lock()

    def __new__(cls):
        if cls._instance is None:
            with cls._lock:
                if cls._instance is None:
                    cls._instance = super().__new__(cls)
                    cls._instance._state = SystemState.OFFLINE
                    cls._instance._active_model = None
                    cls._instance._personality = "Tony Stark"
                    cls._instance._language = "auto"
                    cls._instance._listeners = []
        return cls._instance

    # ── State ──────────────────────────────────────────
    @property
    def state(self) -> SystemState:
        return self._state

    def set_state(self, new_state: SystemState):
        old = self._state
        self._state = new_state
        if old != new_state:
            log.info(f"State: {old.value} → {new_state.value}")
            self._notify()

    # ── Active Model ───────────────────────────────────
    @property
    def active_model(self) -> str | None:
        return self._active_model

    def set_active_model(self, model_key: str | None):
        self._active_model = model_key
        log.info(f"Active model: {model_key}")
        self._notify()

    # ── Personality ────────────────────────────────────
    @property
    def personality(self) -> str:
        return self._personality

    def set_personality(self, p: str):
        self._personality = p
        log.info(f"Personality: {p}")

    # ── Language ───────────────────────────────────────
    @property
    def language(self) -> str:
        return self._language

    def set_language(self, lang: str):
        self._language = lang
        log.info(f"Language: {lang}")

    # ── Observer pattern for WebSocket push ────────────
    def add_listener(self, callback):
        self._listeners.append(callback)

    def _notify(self):
        payload = self.snapshot()
        for cb in self._listeners:
            try:
                cb(payload)
            except Exception as e:
                log.error(f"Listener error: {e}")

    def snapshot(self) -> dict:
        return {
            "type": "state_update",
            "state": self._state.value,
            "active_model": self._active_model,
            "personality": self._personality,
            "language": self._language,
        }
