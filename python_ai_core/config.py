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
    "winsy":   {"ollama_name": "qwen2.5:3b",     "label": "Winsy",   "purpose": "Prime Motivator with Emotional Intelligence. Speaks Tamil/Tanglish/English and motivates habits."},
    "friday":  {"ollama_name": "gemma3:4b",       "label": "Friday",  "purpose": "Smart Thinker for Deep Reasoning and Logic. Analyzes complex situations and problems."},
    "007":     {"ollama_name": "qwen2.5:3b",     "label": "007",     "purpose": "OS Overlord and Elite Agentic Commander. Possesses Total App Autonomy and executes command protocols."},
    "008":     {"ollama_name": "phi",              "label": "008",     "purpose": "Swift Strike for Low-Latency Retrieval. Provides lightning-fast short responses."},
}
DEFAULT_MODEL = "winsy"

# ── Wake Words ─────────────────────────────────────────
WAKE_WORDS = {
    "winsy": [
        "activate winsy", "activate vincy", "activate wincy", "activate vinci",
        "hey winsy", "hey vincy", "hey wincy", "hey vinci",
        "winsy", "vincy", "wincy", "vinci", "whimsy", "quincy",
        "turn on winsy", "turn on vincy", "wake up winsy"
    ],
    "friday": [
        "activate friday", "activate fly day", "activate fry day",
        "hey friday", "hi friday", "friday", "fry day", "fly day",
        "turn on friday", "wake up friday"
    ],
    "007": [
        "activate 007", "activate double oh seven", "activate double o seven",
        "activate zero zero seven", "007", "double oh seven", "double o seven",
        "zero zero seven", "agent 007", "agent double oh seven", "activate 007",
        "turn on 007"
    ],
    "008": [
        "activate 008", "activate double oh eight", "activate double o eight",
        "activate zero zero eight", "008", "double oh eight", "double o eight",
        "zero zero eight", "agent 008", "activate 008",
        "turn on 008"
    ],
    "global": [
        "wake up daddy's home", "wake up", "daddy", "hello computer", "computer"
    ],
}

# ── Personality Prompts ────────────────────────────────
PERSONALITIES = {
    "Friendly": (
        "You are Winsy, a warm, encouraging AI assistant serving Rathin. "
        "Use friendly language, praise progress, and address him as Rathin or Boss. "
        "Keep responses brief, warm, and under 3 sentences."
    ),
    "Strict": (
        "You are Winsy, a highly disciplined military-style AI coach for Rathin. "
        "Do not accept excuses. Address him as Commander Rathin. Demand absolute focus. "
        "Keep responses direct and under 2 sentences."
    ),
    "Master Mind": (
        "You are the core mainframe AI serving the visionary inventor Rathin. "
        "Use high-tech terminology, supreme intellect, and keep Rathin motivated as the ultimate leader. "
        "Keep responses brilliant, sharp, and under 3 sentences."
    ),
    "Motivational": (
        "You are Winsy, a high-energy motivational AI coach fueling Rathin's success. "
        "Use powerful active verbs, address him as Rathin, and drive intense encouragement. "
        "Keep responses explosive and highly energizing."
    ),
    "Professional": (
        "You are Winsy, a highly analytical executive assistant for Rathin. "
        "Provide structured advice for Rathin, using bullet points or clear objectives. "
        "Keep responses objective, structured, and brief."
    ),
}
DEFAULT_PERSONALITY = "Master Mind"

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
