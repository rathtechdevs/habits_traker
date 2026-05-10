"""
NeuroHabit AI OS — Model Manager
Handles loading, unloading, and switching of Ollama models with strict
single-model-in-RAM enforcement for 8 GB machines.
"""

import asyncio
import httpx
import psutil
from config import MODELS, DEFAULT_MODEL, OLLAMA_BASE_URL
from state_manager import StateManager, SystemState
from logger import get_logger

log = get_logger("MODEL-MGR")
sm  = StateManager()


class ModelManager:
    """Manages the lifecycle of local Ollama models with physical RAM safety checks."""

    def __init__(self):
        self._loaded_model: str | None = None

    # ── Public API ─────────────────────────────────────

    def _check_system_ram(self) -> bool:
        """Verify enough raw RAM exists to not risk immediate lockup."""
        try:
            ram = psutil.virtual_memory()
            free_gb = ram.available / (1024 ** 3)
            log.debug(f"Hardware check: {free_gb:.2f} GB available physical memory.")
            
            if ram.percent > 95:
                log.warning(f"⚠️ SYSTEM RAM CRITICAL: {ram.percent}%. Model load deferred.")
                return False
            return True
        except Exception as e:
            log.error(f"RAM check failed: {e}")
            return True # Assume OK if measurement fails

    async def check_ollama(self) -> bool:
        """Return True if the Ollama daemon is reachable."""
        try:
            async with httpx.AsyncClient(timeout=3) as client:
                r = await client.get(OLLAMA_BASE_URL)
                return r.status_code == 200
        except Exception:
            return False

    async def list_available_models(self) -> list[str]:
        """Return the names of models already pulled locally."""
        try:
            async with httpx.AsyncClient(timeout=5) as client:
                r = await client.get(f"{OLLAMA_BASE_URL}/api/tags")
                if r.status_code == 200:
                    return [m["name"] for m in r.json().get("models", [])]
        except Exception as e:
            log.error(f"Failed to list models: {e}")
        return []

    async def warmup(self, model_key: str) -> bool:
        """Load a model into RAM with a minimal prompt (single-token predict)."""
        if model_key not in MODELS:
            log.error(f"Unknown model key: {model_key}")
            return False

        # 🛡️ Pre-Check Hardware integrity
        if not self._check_system_ram():
             sm.set_state(SystemState.ERROR)
             return False

        ollama_name = MODELS[model_key]["ollama_name"]

        # ── Explicitly Purge existing models from memory ────
        if self._loaded_model and self._loaded_model != model_key:
            log.info(f"Initiating hard purge of legacy model {self._loaded_model}")
            await self.unload()
            await asyncio.sleep(1) # Yield time for buffer collection

        sm.set_state(SystemState.ACTIVATING_AI)
        log.info(f"Warming up {MODELS[model_key]['label']} ({ollama_name})…")

        try:
            async with httpx.AsyncClient(timeout=60) as client:
                r = await client.post(
                    f"{OLLAMA_BASE_URL}/api/generate",
                    json={
                        "model": ollama_name,
                        "prompt": "ping",
                        "stream": False,
                        "options": {"num_predict": 1, "num_thread": 4},
                    },
                )
                if r.status_code == 200:
                    self._loaded_model = model_key
                    sm.set_active_model(model_key)
                    log.info(f"✅ {MODELS[model_key]['label']} warm and ready.")
                    return True
        except Exception as e:
            log.error(f"Warmup failed: {e}")

        sm.set_state(SystemState.ERROR)
        return False

    async def unload(self):
        """Actively purges model from VRAM using zero keep_alive."""
        if self._loaded_model:
            label = MODELS.get(self._loaded_model, {}).get("label", self._loaded_model)
            ollama_name = MODELS.get(self._loaded_model, {}).get("ollama_name")
            
            log.info(f"Sending Active Purge Command to Ollama for {label}...")
            try:
                async with httpx.AsyncClient(timeout=10) as client:
                    # Sending blank prompt with keep_alive set to '0' forces immediate unload
                    await client.post(
                        f"{OLLAMA_BASE_URL}/api/generate",
                        json={"model": ollama_name, "keep_alive": "0"}
                    )
                log.info(f"✅ Memory Purge Accepted for {label}.")
            except Exception as e:
                log.warning(f"Purge call soft-failed: {e}")
            
            self._loaded_model = None
            sm.set_active_model(None)

    async def switch_to(self, model_key: str) -> bool:
        """Full safe switch: unload → warmup → update state."""
        if self._loaded_model == model_key:
            log.info(f"{MODELS[model_key]['label']} is already loaded.")
            return True
        return await self.warmup(model_key)

    @property
    def current_model_key(self) -> str | None:
        return self._loaded_model

    @property
    def current_ollama_name(self) -> str | None:
        if self._loaded_model:
            return MODELS[self._loaded_model]["ollama_name"]
        return None
