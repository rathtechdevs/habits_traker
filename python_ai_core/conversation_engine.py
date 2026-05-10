"""
NeuroHabit AI OS — Conversation Engine
Streams responses from Ollama and manages a rolling short-term memory window.
"""

import asyncio
import json
import httpx
from config import OLLAMA_BASE_URL, PERSONALITIES, DEFAULT_PERSONALITY, MAX_CONTEXT_MESSAGES
from state_manager import StateManager, SystemState
from model_manager import ModelManager
from memory_engine import MemoryEngine
from logger import get_logger

log = get_logger("CONVO")
sm  = StateManager()


class ConversationEngine:
    """Manages conversation history and streams Ollama responses."""

    def __init__(self, model_manager: ModelManager):
        self._mm = model_manager
        self._memory = MemoryEngine()
        self._history: list[dict] = []  # rolling message window

    def clear_history(self):
        self._history.clear()
        self._memory.clear_session()
        log.info("Conversation history cleared.")

    def add_message(self, role: str, content: str):
        self._history.append({"role": role, "content": content})
        self._memory.add_message(role, content)
        # Trim to rolling window
        if len(self._history) > MAX_CONTEXT_MESSAGES:
            self._history = self._history[-MAX_CONTEXT_MESSAGES:]

    async def generate_stream(self, user_text: str, context: dict | None = None):
        """
        Async generator that yields response chunks from Ollama.
        `context` may contain tasks, habits, discipline_score etc.
        """
        model_name = self._mm.current_ollama_name
        if not model_name:
            yield "⚡ No AI model loaded. Say a wake word to activate."
            return

        # ── Build system prompt ────────────────────────
        personality_key = sm.personality
        system_prompt = PERSONALITIES.get(personality_key, PERSONALITIES[DEFAULT_PERSONALITY])

        # 🕵️‍♂️ INJECT AI-007 AGENCY PROTOCOL & PERSONA
        system_prompt += "\n\nYou are strictly 'AGENT AI-007'. Respond as a brilliant, highly efficient, tactical intelligence officer. Act as the absolute executor of Commander Rathin's ecosystem."
        system_prompt += "\n\n[OPERATIONAL PROTOCOL AI-007]:"
        system_prompt += "\nIf the user requests an action, append EXACTLY ONE command tag to your reply."
        system_prompt += "\nCommand Rules:"
        system_prompt += "\n- Create Task: [007:TASK_CREATE|title:Text Here]"
        system_prompt += "\n- Complete Task: [007:TASK_DONE|id:TaskID_From_Context]"
        system_prompt += "\n- Delete Habit/Task: [007:HABIT_DELETE|id:HabitID_From_Context]"
        system_prompt += "\n- Navigate UI: [007:UI_NAV|route:/stats OR /tasks OR /habits OR /dashboard]"
        system_prompt += "\n- Window Control: [007:UI_TERMINAL|mode:minimize OR restore]"
        system_prompt += "\nExample: \"[007:TASK_DONE|id:uuid123] Affirmative Boss, task completed.\""
        system_prompt += "\nCRITICAL: ONLY use valid tags. Do NOT make up tag names."

        if context:
            system_prompt += "\n\n[USER REAL-TIME CONTEXT]:"
            if "discipline_score" in context:
                system_prompt += f"\n- Discipline Score: {context['discipline_score']}/100"
            if "habits" in context:
                for h in context["habits"]:
                    hid = h.get('id','unknown')
                    h_title = h.get('title','')
                    system_prompt += f"\n- Habit (ID: {hid}): '{h_title}' streak {h.get('streak',0)} days"
            if "tasks" in context:
                for t in context["tasks"]:
                    tid = t.get('id','unknown')
                    title = t.get('title','Untitled')
                    status = t.get('status','pending')
                    system_prompt += f"\n- Task (ID: {tid}): '{title}' [{status}]"
            system_prompt += "\nBe direct, brilliant, and concise."

        # ── Prepare messages ───────────────────────────
        self.add_message("user", user_text)
        messages = [{"role": "system", "content": system_prompt}] + self._history

        sm.set_state(SystemState.THINKING)

        payload = {
            "model": model_name,
            "messages": messages,
            "stream": True,
            "options": {"num_predict": 200, "num_thread": 4},
        }

        full_response = ""
        try:
            async with httpx.AsyncClient(timeout=60) as client:
                async with client.stream("POST", f"{OLLAMA_BASE_URL}/api/chat", json=payload) as resp:
                    sm.set_state(SystemState.STREAMING_RESPONSE)
                    async for line in resp.aiter_lines():
                        if not line.strip():
                            continue
                        try:
                            data = json.loads(line)
                            chunk = data.get("message", {}).get("content", "")
                            if chunk:
                                full_response += chunk
                                yield chunk
                        except json.JSONDecodeError:
                            pass

            self.add_message("assistant", full_response)
            log.info(f"Response complete ({len(full_response)} chars)")

        except Exception as e:
            log.error(f"Ollama stream error: {e}")
            yield "⚡ Neural core offline. Please ensure Ollama is running."
            sm.set_state(SystemState.ERROR)
