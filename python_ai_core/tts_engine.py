"""
NeuroHabit AI OS — TTS Engine
Speaks text aloud using Windows native System.Speech via subprocess.
Mutes the microphone during playback to prevent self-feedback loops.
"""

import subprocess
import threading
from logger import get_logger

log = get_logger("TTS")

# Global flag that the wake/speech engine can check
is_speaking = False
_lock = threading.Lock()


def speak(text: str):
    """Speak text synchronously using Windows System.Speech, blocking until done."""
    global is_speaking

    clean = (
        text.replace('"', "'")
            .replace("\n", " ")
            .replace("\r", " ")
            .replace("*", "")
            .replace("#", "")
            .replace("`", "")
            .strip()
    )
    if not clean:
        return

    with _lock:
        is_speaking = True

    log.info(f"Speaking: {clean[:60]}…")

    try:
        # Synchronous .Speak() keeps the process alive until audio finishes
        cmd = (
            'Add-Type -AssemblyName System.Speech; '
            '$s = New-Object System.Speech.Synthesis.SpeechSynthesizer; '
            f'$s.Speak("{clean}")'
        )
        subprocess.run(
            ["powershell", "-NoProfile", "-Command", cmd],
            timeout=30,
            capture_output=True,
        )
    except subprocess.TimeoutExpired:
        log.warning("TTS timed out after 30s")
    except Exception as e:
        log.error(f"TTS error: {e}")
    finally:
        with _lock:
            is_speaking = False
        log.debug("TTS finished, mic can resume.")


def speak_async(text: str):
    """Fire-and-forget: runs speak() in a background thread."""
    global is_speaking
    # 🔐 Slam the lock IMMEDIATELY here to close the race condition gap!
    with _lock:
        is_speaking = True
        
    t = threading.Thread(target=speak, args=(text,), daemon=True)
    t.start()
    return t
