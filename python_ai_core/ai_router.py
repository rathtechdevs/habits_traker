"""
NeuroHabit AI OS — AI Router
Receives user text after wake-word activation, determines whether it is
a system command or a conversational query, and dispatches accordingly.
"""

from config import MODELS
from state_manager import StateManager, SystemState
from model_manager import ModelManager
from conversation_engine import ConversationEngine
import tts_engine
from logger import get_logger

log = get_logger("ROUTER")
sm  = StateManager()


# ── Built-in command shortcuts ─────────────────────────
COMMANDS = {
    "open dashboard":    "cmd:navigate:/dashboard",
    "show pending tasks":"cmd:navigate:/tasks",
    "start focus mode":  "cmd:focus:start",
    "stop focus mode":   "cmd:focus:stop",
    "motivate me":       "cmd:motivate",
    "summarize my day":  "cmd:summary",
    "switch ai":         "cmd:switch",
    "change language":   "cmd:language",
}


class AIRouter:
    """Dispatches transcribed user speech to commands or LLM conversation."""

    def __init__(self, model_manager: ModelManager, conversation_engine: ConversationEngine):
        self._mm = model_manager
        self._ce = conversation_engine

    async def route(self, text: str, context: dict | None = None) -> dict:
        """
        Process user text and return a result dict:
          {"type": "command", "action": "...", "spoken": "..."}
          {"type": "response", "text": "full response", "chunks": [...]}
        """
        lower = text.lower().strip()

        # ── Check for model-switch commands ────────────
        for model_key, info in MODELS.items():
            triggers = [f"switch to {info['label'].lower()}", f"activate {info['label'].lower()}"]
            if any(t in lower for t in triggers):
                ok = await self._mm.switch_to(model_key)
                msg = f"⚡ {info['label']} activated." if ok else f"Failed to load {info['label']}."
                tts_engine.speak_async(msg)
                return {"type": "command", "action": f"switch:{model_key}", "spoken": msg}

        # ── Check for built-in system commands ─────────
        for trigger, action in COMMANDS.items():
            if trigger in lower:
                msg = f"⚡ Executing: {trigger}."
                tts_engine.speak_async(msg)
                return {"type": "command", "action": action, "spoken": msg}

        # ── Fall through to LLM conversation ───────────
        sm.set_state(SystemState.THINKING)
        chunks = []
        full = ""
        async for chunk in self._ce.generate_stream(text, context):
            chunks.append(chunk)
            full += chunk

        sm.set_state(SystemState.SPEAKING)
        tts_engine.speak_async(full)

        sm.set_state(SystemState.COOLDOWN)
        return {"type": "response", "text": full, "chunks": chunks}
