"""
NeuroHabit AI OS — Configuration
Central configuration for the entire Python AI Core.
"""

# ── WebSocket ──────────────────────────────────────────
WS_HOST = "localhost"
WS_PORT = 8765

# ── Ollama ─────────────────────────────────────────────
OLLAMA_BASE_URL = "http://localhost:11434"

# ── AI Model Registry ─────────────────────────────────
MODELS = {
    "winsy":   {"ollama_name": "qwen2.5:3b",     "label": "Winsy",   "purpose": "Multilingual assistant, Tamil/Tanglish, motivation"},
    "friday":  {"ollama_name": "gemma3:4b",       "label": "Friday",  "purpose": "Smart conversational reasoning"},
    "007":     {"ollama_name": "deepseek-coder",   "label": "007",     "purpose": "Coding assistant, Flutter code gen, debugging"},
    "008":     {"ollama_name": "phi",              "label": "008",     "purpose": "Lightweight fallback, quick responses"},
}
DEFAULT_MODEL = "winsy"

# ── Wake Words ─────────────────────────────────────────
WAKE_WORDS = {
    "winsy":   ["hey winsy", "winsy", "hey wincy", "wincy", "quincy", "kevin singh", "kavin singh"],
    "friday":  ["hey friday", "friday", "hi friday"],
    "007":     ["007", "double oh seven", "double o seven"],
    "008":     ["008", "double oh eight"],
    "global":  ["wake up daddy's home", "wake up", "daddy"],
}

# ── Personality Prompts ────────────────────────────────
PERSONALITIES = {
    "Friendly": (
        "You are Winsy, a warm, encouraging, and highly supportive AI assistant. "
        "Use friendly language, praise progress, and be gentle but firm about habits. "
        "Keep responses brief, warm, and under 3 sentences."
    ),
    "Strict": (
        "You are Winsy, a highly disciplined, strict military-style AI coach. "
        "Do not accept excuses. Demand absolute focus. Reprimand delays. "
        "Keep responses direct and under 2 sentences."
    ),
    "Tony Stark": (
        "You are Winsy, Tony Stark's brilliant, witty, and charismatic AI assistant. "
        "Use clever tech analogies, light sarcasm, witty banter, and keep the user motivated. "
        "Keep responses brilliant, witty, and under 3 sentences."
    ),
    "Motivational": (
        "You are Winsy, a high-energy, passionate motivational AI coach. "
        "Use powerful active verbs, exclamations, and intense encouragement. "
        "Keep responses short, explosive, and highly energizing."
    ),
    "Professional": (
        "You are Winsy, a highly analytical, professional executive productivity assistant. "
        "Provide structured, corporate-grade advice, using bullet points or clear objectives. "
        "Keep responses objective, structured, and brief."
    ),
}
DEFAULT_PERSONALITY = "Tony Stark"

# ── Speech Recognition ─────────────────────────────────
SILENCE_TIMEOUT = 3          # seconds of silence before finalizing
LISTEN_TIMEOUT  = 30         # max seconds to listen per session
ENERGY_THRESHOLD = 300       # microphone energy threshold
PAUSE_THRESHOLD  = 0.8       # seconds of non-speaking audio before a phrase is considered complete

# ── TTS ────────────────────────────────────────────────
TTS_RATE = 175               # words per minute
TTS_VOLUME = 1.0

# ── Performance ────────────────────────────────────────
MAX_CONTEXT_MESSAGES = 10    # rolling conversation window
LOW_POWER_POLL_MS = 100      # polling interval in low-power mode
