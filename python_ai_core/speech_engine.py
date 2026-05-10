"""
NeuroHabit AI OS — Speech Engine
Captures audio from the default microphone using sounddevice + speech_recognition.
Automatically pauses during TTS playback to prevent self-triggering.

Uses Google's free Web Speech API for recognition. No API key needed.
"""

import io
import wave
import threading
import numpy as np
import sounddevice as sd
import speech_recognition as sr
from config import SILENCE_TIMEOUT, LISTEN_TIMEOUT, ENERGY_THRESHOLD
import tts_engine
from logger import get_logger

log = get_logger("SPEECH")

SAMPLE_RATE = 16000
CHANNELS    = 1


class SpeechEngine:
    """Records audio via sounddevice, converts to WAV, and feeds to Google STT."""

    def __init__(self):
        self._recognizer = sr.Recognizer()
        self._recognizer.energy_threshold = ENERGY_THRESHOLD
        self._stop_event = threading.Event()

    def calibrate(self):
        """Record a brief ambient sample to estimate noise floor."""
        log.info("Calibrating ambient noise (1s)…")
        try:
            ambient = sd.rec(int(SAMPLE_RATE * 1), samplerate=SAMPLE_RATE,
                             channels=CHANNELS, dtype='int16')
            sd.wait()
            energy = np.abs(ambient).mean()
            self._recognizer.energy_threshold = max(ENERGY_THRESHOLD, int(energy * 1.5))
            log.info(f"Energy threshold: {self._recognizer.energy_threshold}")
        except Exception as e:
            log.warning(f"Calibration skipped: {e}")

    def listen_once(self) -> str | None:
        """
        Block until one phrase is captured. Returns recognized text or None.
        Skips while TTS is speaking.
        """
        # Wait until TTS finishes
        while tts_engine.is_speaking:
            self._stop_event.wait(0.1)
            if self._stop_event.is_set():
                return None

        try:
            log.debug("Mic open — recording…")
            # Record up to LISTEN_TIMEOUT seconds
            frames = sd.rec(
                int(SAMPLE_RATE * LISTEN_TIMEOUT),
                samplerate=SAMPLE_RATE,
                channels=CHANNELS,
                dtype='int16',
            )
            # Wait for silence-based stop or full timeout
            sd.wait()

            if self._stop_event.is_set():
                return None

            # Convert numpy → WAV bytes → AudioData for speech_recognition
            wav_buffer = io.BytesIO()
            with wave.open(wav_buffer, 'wb') as wf:
                wf.setnchannels(CHANNELS)
                wf.setsampwidth(2)  # 16-bit
                wf.setframerate(SAMPLE_RATE)
                wf.writeframes(frames.tobytes())

            wav_buffer.seek(0)
            with sr.AudioFile(wav_buffer) as source:
                audio = self._recognizer.record(source)

            text = self._recognizer.recognize_google(audio)
            log.info(f"Heard: \"{text}\"")
            return text

        except sr.UnknownValueError:
            log.debug("Could not understand audio.")
        except sr.RequestError as e:
            log.error(f"Google STT API error: {e}")
        except Exception as e:
            log.error(f"Recording error: {e}")
        return None

    def stop(self):
        self._stop_event.set()
        try:
            sd.stop()
        except Exception:
            pass

    def reset(self):
        self._stop_event.clear()
