"""
NeuroHabit AI OS — AI Router
Receives user text after wake-word activation, determines whether it is
a system command or a conversational query, and dispatches accordingly.
"""

from config import MODELS
from state_manager import StateManager, SystemState
from model_manager import ModelManager
from conversation_engine import ConversationEngine
from command_router import CommandRouter
import tts_engine
import re
from logger import get_logger

log = get_logger("ROUTER")
sm  = StateManager()


# ── Built-in command shortcuts for UI Navigation ────────────────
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
                tts_engine.speak_async(msg, model_key)
                return {"type": "command", "action": f"switch:{model_key}", "spoken": msg}

        # ── Check for physical system/automation commands (LOCKED DOWN FROM WINSY) ──────────
        is_os_intent = "open " in lower or "close " in lower or "shutdown" in lower or "turn off" in lower
        if self._mm.current_model_key != "winsy" and is_os_intent:
            success = CommandRouter.execute_system_command(lower)
            if success:
                msg = "⚡ Executing System Operation, Boss."
                if "shutdown" in lower or "turn off" in lower:
                    msg = "🚨 Critical Directive Received. Initiating system shutdown sequence. Goodbye Commander."
                elif "close" in lower:
                    msg = "✅ Termination command processed."
                
                tts_engine.speak_async(msg, self._mm.current_model_key)
                return {"type": "command", "action": "system:launch", "spoken": msg}

        # ── Check for built-in system navigation commands (LOCKED DOWN FROM WINSY) ─────────
        if self._mm.current_model_key != "winsy":
            for trigger, action in COMMANDS.items():
                if trigger in lower:
                    msg = f"⚡ Executing: {trigger}."
                    tts_engine.speak_async(msg, self._mm.current_model_key)
                    return {"type": "command", "action": action, "spoken": msg}

        # ── Fall through to LLM conversation ───────────
        sm.set_state(SystemState.THINKING)
        chunks = []
        full = ""
        
        try:
            async for chunk in self._ce.generate_stream(text, context):
                chunks.append(chunk)
                full += chunk
            
            # 🕵️‍♂️ AI-007 AGENTIC EXTRACTION MATRIX
            extracted_cmd = None
            pattern = r"\[007:(?P<action>[^|\]]+)(?:\|(?P<payload>[^\]]+))?\]"
            match = re.search(pattern, full)
            
            if match:
                action = match.group('action').strip()
                payload_raw = match.group('payload') or ""
                
                args = {}
                if ":" in payload_raw:
                    # Split by first colon only to allow colons in text titles
                    parts = payload_raw.split(":", 1)
                    args[parts[0].strip()] = parts[1].strip()
                
                extracted_cmd = {"action": action, "args": args}
                log.info(f"🛸 AI-007 COMMAND INTERCEPTED: {action} -> {args}")
                
                # 🧹 CLEAN SPEECH: Strip the bracketed tag so TTS doesn't say "Bracket 007 colon..."
                full = re.sub(pattern, "", full).strip()

            # ⚠️ HYPER-SAFE CHECK: If the AI literally produced nothing, it's broken!
            if not full.strip() and not extracted_cmd:
                raise ValueError("Ollama generation resulted in zero length response.")

            sm.set_state(SystemState.SPEAKING)
            tts_engine.speak_async(full, self._mm.current_model_key)

            sm.set_state(SystemState.COOLDOWN)
            return {
                "type": "response", 
                "text": full, 
                "chunks": chunks, 
                "agent_cmd": extracted_cmd
            }

        except Exception as e:
            log.error(f"🔥 CRITICAL ROUTING FAILURE: {e}")
            error_msg = "⚠️ Neural pathway severed. Is Ollama running in the background, Boss?"
            
            sm.set_state(SystemState.ERROR)
            tts_engine.speak_async(error_msg, self._mm.current_model_key)
            
            # Return formatted error chunk so the UI doesn't freeze!
            return {"type": "response", "text": error_msg, "chunks": [error_msg]}
