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


def speak(text: str, model_key: str = None):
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

    key = (model_key or "").lower()
    log.info(f"Speaking [{key}]: {clean[:60]}…")

    # Construct specialized voice adjustments for different personas
    voice_setup = ""
    if "winsy" in key or "friday" in key:
        voice_setup += "$s.SelectVoice('Microsoft Zira Desktop'); "
        if "friday" in key:
             voice_setup += "$s.Rate = -1; " # Slightly slower, calmer for Friday
        else:
             voice_setup += "$s.Rate = 1; "  # Energetic for Winsy
    elif "007" in key or "008" in key:
        voice_setup += "$s.SelectVoice('Microsoft David Desktop'); "
        voice_setup += "$s.Rate = 1; "

    try:
        cmd = (
            'Add-Type -AssemblyName System.Speech; '
            '$s = New-Object System.Speech.Synthesis.SpeechSynthesizer; '
            f'{voice_setup}'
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


def speak_async(text: str, model_key: str = None):
    """Fire-and-forget: runs speak() in a background thread."""
    global is_speaking
    with _lock:
        is_speaking = True
        
    t = threading.Thread(target=speak, args=(text, model_key), daemon=True)
    t.start()
    return t
