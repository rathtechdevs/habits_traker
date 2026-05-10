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
        self.on_volume_change = None  # Callback hook for real-time volume (rms: float) -> None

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
        Captures a single spoken phrase dynamically by monitoring energy levels.
        Returns text immediately when silence is detected.
        """
        # Wait until TTS finishes
        while tts_engine.is_speaking:
            self._stop_event.wait(0.1)
            if self._stop_event.is_set():
                return None

        log.debug("Mic open — listening for voice activity…")
        
        # High-Resolution chunks (0.1s) for butter-smooth visualization
        chunk_seconds = 0.1
        chunk_size = int(SAMPLE_RATE * chunk_seconds)
        
        audio_chunks = []
        silent_chunks = 0
        is_recording_voice = False
        
        silence_threshold = self._recognizer.energy_threshold
        # 15 chunks of 0.1s = 1.5 seconds of silence limit
        max_silence_chunks = 15 
        # 100 chunks of 0.1s = 10 seconds maximum safe record limit
        max_total_chunks = 100 

        try:
            with sd.InputStream(samplerate=SAMPLE_RATE, channels=CHANNELS, dtype='int16') as stream:
                for _ in range(max_total_chunks):
                    if self._stop_event.is_set():
                        return None

                    # 🚨 ABSOLUTE KILL-SWITCH: If AI suddenly starts talking, ABORT stream instantly!
                    if tts_engine.is_speaking:
                        log.debug("🔇 TTS started mid-record — self-terminating microphone thread.")
                        return None
                        
                    chunk, overflowed = stream.read(chunk_size)
                    audio_chunks.append(chunk)
                    
                    rms = float(np.abs(chunk).mean())
                    
                    # 📡 STREAM LIVE VOLUME TO CALLBACK 
                    if self.on_volume_change:
                        self.on_volume_change(rms)
                    
                    if rms > silence_threshold:
                        is_recording_voice = True
                        silent_chunks = 0
                    else:
                        if is_recording_voice:
                            silent_chunks += 1
                            
                    if is_recording_voice and silent_chunks >= max_silence_chunks:
                        log.debug("Silence detected — ending capture.")
                        break

            # Zero out volume once recording phase is over
            if self.on_volume_change:
                self.on_volume_change(0.0)

            if not audio_chunks or not is_recording_voice:
                return None

            # Combine all chunks into a single Numpy array
            combined = np.concatenate(audio_chunks, axis=0)

            # Convert numpy → WAV bytes → AudioData for speech_recognition
            wav_buffer = io.BytesIO()
            with wave.open(wav_buffer, 'wb') as wf:
                wf.setnchannels(CHANNELS)
                wf.setsampwidth(2)  # 16-bit
                wf.setframerate(SAMPLE_RATE)
                wf.writeframes(combined.tobytes())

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
