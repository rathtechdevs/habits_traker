"""
NeuroHabit AI OS — WebSocket Server
Bidirectional real-time bridge between the Python AI Core and Flutter UI.

Outbound events (Python → Flutter):
  state_update   – system state changed
  transcript     – partial or final recognized speech
  ai_chunk       – streaming LLM response chunk
  ai_done        – LLM response complete
  command        – system command for Flutter to execute
  error          – error message

Inbound events (Flutter → Python):
  set_personality – change AI personality
  set_language    – change response language
  switch_model   – switch active AI model
  send_text      – text input from chat box (skip mic)
  stop_listening  – manually stop mic
  user_context   – push updated habits/tasks/score
"""

import asyncio
import json
import websockets
from config import WS_HOST, WS_PORT, MODELS
from state_manager import StateManager
from logger import get_logger
import tts_engine

log = get_logger("WS-SERVER")
sm  = StateManager()

# Track all connected Flutter clients
_clients: set[websockets.WebSocketServerProtocol] = set()
main_loop: asyncio.AbstractEventLoop | None = None

# Reference holders set by main.py
_ai_router = None
_model_manager = None
_wake_engine = None
_conversation_engine = None
_manual_wake_handler = None  # Used for one-click UI activation bypass
_user_context: dict = {}


def set_dependencies(ai_router, model_manager, wake_engine, conversation_engine=None):
    global _ai_router, _model_manager, _wake_engine, _conversation_engine
    _ai_router = ai_router
    _model_manager = model_manager
    _wake_engine = wake_engine
    _conversation_engine = conversation_engine


async def broadcast(payload: dict):
    """Send a JSON message to every connected Flutter client."""
    if not _clients:
        return
    msg = json.dumps(payload)
    await asyncio.gather(
        *[client.send(msg) for client in _clients],
        return_exceptions=True,
    )


def _sync_broadcast(payload: dict):
    """Called from sync threads (e.g., state_manager listener)."""
    try:
        loop = asyncio.get_running_loop()
        loop.create_task(broadcast(payload))
    except RuntimeError:
        pass  # No running loop yet


async def _handle_client(ws: websockets.WebSocketServerProtocol):
    global _user_context
    _clients.add(ws)
    log.info(f"Flutter client connected. Total: {len(_clients)}")

    # Send current snapshot immediately
    await ws.send(json.dumps(sm.snapshot()))

    try:
        async for raw in ws:
            try:
                msg = json.loads(raw)
                event = msg.get("type", "")

                if event == "set_personality":
                    sm.set_personality(msg.get("value", "Tony Stark"))
                    await broadcast(sm.snapshot())

                elif event == "set_language":
                    sm.set_language(msg.get("value", "auto"))
                    await broadcast(sm.snapshot())

                elif event == "switch_model":
                    model_key = msg.get("value", "winsy")
                    if _model_manager:
                        ok = await _model_manager.switch_to(model_key)
                        label = MODELS.get(model_key, {}).get("label", model_key)
                        if ok:
                            activation_msg = f"⚡ {label} online, Boss."
                            tts_engine.speak_async(activation_msg)
                        await broadcast({
                            "type": "model_switch",
                            "success": ok,
                            "model": model_key,
                            "state": sm.state.value,
                            "active_model": model_key if ok else sm.active_model,
                        })

                elif event == "send_text":
                    text = msg.get("text", "").strip()
                    if text and _ai_router:
                        await broadcast({"type": "transcript", "text": text, "final": True})
                        result = await _ai_router.route(text, _user_context)

                        if result["type"] == "response":
                            for chunk in result.get("chunks", []):
                                await broadcast({"type": "ai_chunk", "text": chunk})
                            await broadcast({"type": "ai_done", "text": result["text"]})
                        elif result["type"] == "command":
                            await broadcast({"type": "command", "action": result["action"], "spoken": result["spoken"]})

                elif event == "stop_listening":
                    if _wake_engine:
                        _wake_engine.stop()

                elif event == "user_context":
                    _user_context = msg.get("data", {})
                    log.debug(f"User context updated: {list(_user_context.keys())}")

                elif event == "clear_memory":
                    if _conversation_engine:
                        _conversation_engine.clear_history()
                    await broadcast({"type": "memory_cleared"})

                elif event == "manual_wake":
                    if _manual_wake_handler:
                        # Schedule the wake subroutine without blocking socket reader
                        asyncio.create_task(_manual_wake_handler())

                elif event == "get_status":
                    await ws.send(json.dumps(sm.snapshot()))

                else:
                    log.warning(f"Unknown event: {event}")

            except json.JSONDecodeError:
                log.warning("Received non-JSON message.")
    except websockets.ConnectionClosed:
        pass
    finally:
        _clients.discard(ws)
        log.info(f"Flutter client disconnected. Total: {len(_clients)}")


async def start_server():
    """Start the WebSocket server and register the state-change broadcaster."""
    global main_loop
    main_loop = asyncio.get_running_loop()
    
    sm.add_listener(_sync_broadcast)

    server = await websockets.serve(_handle_client, WS_HOST, WS_PORT)
    log.info(f"⚡ WebSocket server live on ws://{WS_HOST}:{WS_PORT}")
    await server.wait_closed()
