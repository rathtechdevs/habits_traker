"""
NeuroHabit AI OS — Wake Word Engine
Runs a lightweight continuous listener in low-power mode.
Only activates full speech recognition after a wake word is detected.
"""

import threading
from config import WAKE_WORDS, MODELS
from speech_engine import SpeechEngine
from state_manager import StateManager, SystemState
import tts_engine
from logger import get_logger

log = get_logger("WAKE")
sm  = StateManager()


class WakeEngine:
    """Continuous low-power listener that scans for wake words."""

    def __init__(self, speech_engine: SpeechEngine):
        self._se = speech_engine
        self._running = False
        self._thread: threading.Thread | None = None
        self._on_wake_callback = None        # (model_key, full_text) -> None

    def set_callback(self, callback):
        """Register a function to call when a wake word is detected."""
        self._on_wake_callback = callback

    def start(self):
        if self._running:
            return
        self._running = True
        self._se.reset()
        self._thread = threading.Thread(target=self._loop, daemon=True)
        self._thread.start()
        log.info("👂 Low-power wake-word listener started.")

    def stop(self):
        self._running = False
        self._se.stop()
        log.info("Wake listener stopped.")

    def _loop(self):
        sm.set_state(SystemState.LOW_POWER_LISTENING)
        while self._running:
            # 🔇 SAFETY INTERLOCK: Surrender control if system is speaking OR in active conversation
            if tts_engine.is_speaking or sm.state not in [SystemState.LOW_POWER_LISTENING, SystemState.IDLE]:
                import time
                time.sleep(0.2) # High-frequency check for return-to-sleep
                continue

            text = self._se.listen_once()
            if text is None:
                continue

            lower = text.lower().strip()
            detected_model = self._match_wake_word(lower)

            if detected_model:
                sm.set_state(SystemState.WAKE_WORD_DETECTED)
                log.info(f"🔊 Wake word detected → model '{detected_model}'")

                if self._on_wake_callback:
                    self._on_wake_callback(detected_model, text)

                # Wait here until system actually finishes processing so we don't lock mic
                import time
                while self._running and sm.state not in [SystemState.LOW_POWER_LISTENING, SystemState.IDLE]:
                     time.sleep(0.2)

    @staticmethod
    def _match_wake_word(text: str) -> str | None:
        """
        Check if text contains a wake word. Returns the model key or None.
        Global wake words default to the 'winsy' model.
        """
        import difflib

        # 1️⃣ Step 1: Direct substring containment (High confidence)
        for model_key, phrases in WAKE_WORDS.items():
            if model_key == "global":
                continue
            for phrase in phrases:
                if phrase in text:
                    return model_key

        # 2️⃣ Step 2: Advanced Fuzzy Alignment (Fallback)
        # Split spoken text into words and check if any word OR n-gram matches wake words highly.
        words = text.split()
        for model_key, phrases in WAKE_WORDS.items():
            if model_key == "global":
                continue
            for phrase in phrases:
                # If the phrase is only 1 word, check all spoken words for high similarity
                if " " not in phrase:
                    for w in words:
                        similarity = difflib.SequenceMatcher(None, phrase, w).ratio()
                        if similarity >= 0.82: # Hardcore precision match
                            return model_key
                else:
                    # Phrase is multiple words, check entire text similarity
                    if difflib.SequenceMatcher(None, phrase, text).ratio() >= 0.75:
                        return model_key

        # Check global wake words
        for phrase in WAKE_WORDS.get("global", []):
            if phrase in text:
                return "winsy"  # global defaults to Winsy

        return None
