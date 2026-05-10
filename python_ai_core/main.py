"""
NeuroHabit AI OS — Main Orchestrator
Entry point for the Python AI Core. Boots every subsystem in sequence:
  1. Logger
  2. State Machine → INITIALIZING
  3. Speech Engine (calibrate mic)
  4. Model Manager (check Ollama, warm default model)
  5. Conversation Engine
  6. AI Router
  7. Wake Engine (background thread)
  8. WebSocket Server (main async loop)
"""

import asyncio
import sys
import os
import psutil

from config import DEFAULT_MODEL, MODELS
from logger import get_logger
from state_manager import StateManager, SystemState
from model_manager import ModelManager
from speech_engine import SpeechEngine
from conversation_engine import ConversationEngine
from ai_router import AIRouter
from wake_engine import WakeEngine
import tts_engine
import websocket_server

log = get_logger("MAIN")
sm  = StateManager()


async def on_wake_detected(model_key: str, raw_text: str):
    """Called by WakeEngine when a wake word is heard."""
    label = MODELS[model_key]["label"]
    log.info(f"Activating {label}…")

    # Switch model if needed
    await mm.switch_to(model_key)

    # Speak activation line
    activation = f"⚡ {label} online, Boss."
    tts_engine.speak_async(activation, model_key)

    # Broadcast to Flutter
    await websocket_server.broadcast({
        "type": "wake_detected",
        "model": model_key,
        "label": label,
        "spoken": activation,
    })

    # ── Enter Continuous Conversation Loop ────────────────
    while True:
        sm.set_state(SystemState.LISTENING)
        await websocket_server.broadcast({"type": "state_update", "state": "listening"})

        text = se.listen_once()
        
        # ♾️ PERSISTENCE OVERRIDE: If user remains silent, DO NOT BREAK. Keep listening forever!
        if not text:
            log.debug("👂 Waiting for instruction… (Persistence Mode Active)")
            continue

        clean_text = text.lower().strip()
        
        # 🛑 DEACTIVATION SEQUENCE: Exit loop ONLY upon direct order
        stop_triggers = ["stop now", "deactivate", "go to sleep", f"stop {label.lower()}", f"deactivate {label.lower()}"]
        if any(stop in clean_text for stop in stop_triggers) or clean_text in ["stop", "exit"] or clean_text.startswith("stop ") or clean_text.startswith("deactivate "):
            log.info(f"🛑 Received deactivation directive: '{clean_text}'. Putting system to sleep.")
            tts_engine.speak_async(f"Understood Boss. {label} entering low-power mode now.", model_key)
            # Wait for goodbye message
            while tts_engine.is_speaking:
                await asyncio.sleep(0.1)
            break

        log.info(f"💬 Follow-up heard: \"{text}\"")
        await websocket_server.broadcast({"type": "transcript", "text": text, "final": True})
        
        result = await router.route(text, websocket_server._user_context)

        if result["type"] == "response":
            for chunk in result.get("chunks", []):
                await websocket_server.broadcast({"type": "ai_chunk", "text": chunk})
            await websocket_server.broadcast({"type": "ai_done", "text": result["text"]})
            
            # 🚀 FORWARD EXTRACTED AI-007 AGENT COMMANDS TO FLUTTER
            if result.get("agent_cmd"):
                cmd = result["agent_cmd"]
                await websocket_server.broadcast({
                    "type": "command",
                    "action": cmd["action"],
                    "payload": cmd.get("args", {})
                })
        elif result["type"] == "command":
            await websocket_server.broadcast({
                "type": "command",
                "action": result["action"],
                "spoken": result["spoken"],
            })

        # 🔇 WAIT FOR AUDIO COMPLETION before reopening microphone
        while tts_engine.is_speaking:
            await asyncio.sleep(0.2)

    # Exited loop naturally after deactivation
    sm.set_state(SystemState.COOLDOWN)
    await asyncio.sleep(1)
    sm.set_state(SystemState.IDLE)
    await websocket_server.broadcast({"type": "state_update", "state": "idle"})
    log.info("😴 System fully returned to IDLE state.")


def wake_callback_sync(model_key: str, raw_text: str):
    """Sync wrapper so WakeEngine's thread can schedule the async handler."""
    try:
        # Robustly access running websocket loop from server global storage
        loop = websocket_server.main_loop
        if loop and loop.is_running():
            asyncio.run_coroutine_threadsafe(on_wake_detected(model_key, raw_text), loop)
        else:
            log.error("❌ Critical: WebSocket event loop not available!")
    except Exception as e:
        log.error(f"Callback dispatch failed: {e}")


async def on_manual_wake_trigger():
    """Async handler for UI-driven manual wake activations."""
    # Use the currently active state manager model or fall back to Winsy default
    model_key = sm.snapshot().get("active_model") or "winsy"
    log.info("⚡ Received manual UI override wake signal. Bypassing Wake Word.")
    await on_wake_detected(model_key, "[manual activation]")


# ── Global instances ───────────────────────────────────
se     = SpeechEngine()
mm     = ModelManager()
ce     = ConversationEngine(mm)
router = AIRouter(mm, ce)
we     = WakeEngine(se)

# ── Hook Real-time Audio Volume Streaming ───────────────
def on_volume_stream(rms_level: float):
    """Streams raw volume level asynchronously to the websocket server."""
    try:
        loop = asyncio.get_running_loop()
        # Fire and forget: broadcast raw value to Flutter
        asyncio.run_coroutine_threadsafe(
            websocket_server.broadcast({"type": "audio_volume", "level": rms_level}),
            loop
        )
    except Exception:
        pass # Ignore broadcast errors outside main thread loops

se.on_volume_change = on_volume_stream


async def main():
    sm.set_state(SystemState.INITIALIZING)
    log.info("=" * 50)
    log.info("  NeuroHabit AI OS — Booting…")
    log.info("=" * 50)

    # 🚀 STEP 1: IMMEDIATE NETWORK ACTIVATION
    # We MUST open the socket first so Flutter connects instantly and doesn't show error!
    websocket_server.set_dependencies(router, mm, we, ce)
    websocket_server._manual_wake_handler = on_manual_wake_trigger
    await websocket_server.start_server()
    log.info("✅ Network port bound. Clients can now connect.")

    # 2. Calibrate microphone
    se.calibrate()

    # 3. Check Ollama
    ollama_ok = await mm.check_ollama()
    if ollama_ok:
        log.info("✅ Ollama is reachable.")
        available = await mm.list_available_models()
        log.info(f"Available models: {available}")

        # 4. Warm default model (High latency task)
        await mm.warmup(DEFAULT_MODEL)
    else:
        log.warning("⚠️ Ollama is offline. AI features will be limited.")

    # 5. Register wake callback and start background listener
    we.set_callback(wake_callback_sync)
    we.start()

    sm.set_state(SystemState.IDLE)
    tts_engine.speak_async("Neural core online. All systems ready.")
    
    log.info("💡 Systems ready. Awaiting interaction...")
    
    # 🛑 STEP 6: INFINITE BLOCK
    # Since we detached the server start, we must now hold the thread alive forever.
    await asyncio.Future()


def enforce_single_instance():
    """Search for and terminate any other python instances running this main.py file to prevent collisions."""
    current_pid = os.getpid()
    script_name = os.path.basename(__file__)
    
    for proc in psutil.process_iter(['pid', 'name', 'cmdline']):
        try:
            # Exclude current process
            if proc.info['pid'] == current_pid:
                continue
                
            cmdline = proc.info['cmdline']
            if cmdline and any(script_name in arg for arg in cmdline):
                log.warning(f"🛡️ COLLISION DETECTED: Killing orphaned instance (PID: {proc.info['pid']})")
                proc.terminate()
        except (psutil.NoSuchProcess, psutil.AccessDenied, psutil.ZombieProcess):
            pass

if __name__ == "__main__":
    enforce_single_instance()
    try:
        asyncio.run(main())
    except KeyboardInterrupt:
        log.info("Shutting down…")
        we.stop()
        sys.exit(0)
