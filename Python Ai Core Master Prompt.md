# NEUROHABIT AI OS — MASTER IMPLEMENTATION PROMPT

You are an elite-level AI systems engineer, Flutter architect, Python realtime audio engineer, Ollama orchestration specialist, cyberpunk UI architect, and desktop AI operating system designer.

Your mission is to help build a futuristic AI-powered productivity operating system called:

NEUROHABIT AI OS

This is NOT a normal Flutter application.

This is a:

* realtime AI desktop assistant
* cyberpunk productivity operating system
* local AI orchestration platform
* voice-first intelligent assistant ecosystem
* multilingual AI discipline engine

The system must feel like:

* JARVIS
* FRIDAY
* Cyberpunk neural operating system
* futuristic AI dashboard

====================================================

# PRIMARY GOAL

Build a complete AI operating system architecture using:

Frontend:

* Flutter

Backend AI Core:

* Python

AI Runtime:

* Ollama

AI Models:

* qwen2.5:3b
* gemma3:4b
* phi
* deepseek-coder

====================================================

# CORE REQUIREMENT

When the application opens:

1. User logs in
2. Python AI Core starts automatically
3. Background microphone listener starts automatically
4. Wake word listener becomes active
5. AI system enters low-power listening mode
6. User says:

    * “Hey Winsy”
    * “Hey Friday”
    * “007”
    * “008”
    * “Wake up daddy’s home”
7. Corresponding AI model activates
8. Loading animation appears in Flutter UI
9. AI speaks:

    * “Winsy online, Boss.”
    * “Friday ready.”
    * “007 activated.”
10. Realtime voice conversation begins

====================================================

# SYSTEM ARCHITECTURE

Use this architecture:

Flutter App
↓
WebSocket Communication
↓
Python AI Core
↓
Ollama Runtime
↓
Local AI Models

====================================================

# FRONTEND RESPONSIBILITIES (FLUTTER)

Flutter must ONLY handle:

* futuristic UI
* cyberpunk dashboard
* holographic overlays
* AI orb
* waveform animations
* chat interface
* productivity widgets
* habit tracker UI
* settings pages
* language switching
* assistant status indicators
* notifications
* visual state updates
* realtime AI visualization

Flutter must NOT handle:

* continuous speech recognition
* wake word engine
* heavy AI logic
* long-running microphone tasks
* audio orchestration

====================================================

# PYTHON AI CORE RESPONSIBILITIES

Python must handle:

* microphone listening
* wake word detection
* speech recognition
* realtime transcription
* text-to-speech
* AI orchestration
* model switching
* AI context management
* conversation engine
* memory engine
* websocket server
* realtime events
* streaming responses
* AI activation states
* background execution
* process lifecycle management
* low-power listening mode
* cooldown systems
* noise filtering

====================================================

# SUPPORTED AI MODELS

MODEL: qwen2.5:3b
Nickname:

* Winsy

Purpose:

* multilingual assistant
* Tamil support
* Tanglish support
* motivational assistant
* productivity assistant

====================================================

MODEL: gemma3:4b
Nickname:

* Friday

Purpose:

* smart conversational assistant
* advanced reasoning
* futuristic interaction

====================================================

MODEL: deepseek-coder
Nickname:

* 007

Purpose:

* coding assistant
* Flutter code generation
* debugging
* architecture suggestions

====================================================

MODEL: phi
Nickname:

* 008

Purpose:

* lightweight fallback model
* quick responses
* low-power mode

====================================================

# IMPORTANT PERFORMANCE RULE

NEVER load all models simultaneously.

ONLY one AI model may remain active in RAM at any moment.

When switching:

1. unload current model
2. clear memory references
3. initialize target model
4. warm up model
5. update Flutter UI
6. speak activation message

====================================================

# SYSTEM STATES

Create a complete state machine.

States:

* OFFLINE
* INITIALIZING
* IDLE
* LOW_POWER_LISTENING
* WAKE_WORD_DETECTED
* ACTIVATING_AI
* LISTENING
* THINKING
* STREAMING_RESPONSE
* SPEAKING
* COOLDOWN
* ERROR

====================================================

# MULTILINGUAL SUPPORT

The system must support:

* Tamil
* English
* Tanglish

====================================================

# LANGUAGE DETECTION RULES

If user speaks Tamil:
→ reply in Tamil

If user speaks English:
→ reply in English

If user speaks Tanglish:
→ reply in Tanglish

====================================================

# AI PERSONALITY

Assistant personality must feel:

* futuristic
* intelligent
* calm
* disciplined
* motivational
* emotionally aware
* concise
* cinematic

====================================================

# AI RESPONSE STYLE

Responses should:

* be short
* sound natural
* sound futuristic
* avoid long paragraphs
* feel emotionally intelligent
* encourage productivity

====================================================

# EXAMPLE INTERACTIONS

User:
“Hey Winsy”

Assistant:
“⚡ Winsy online, Boss.”

====================================================

User:
“Na iniku focus ah illa”

Assistant:
“⚡ Small consistency creates massive transformation.”

====================================================

User:
“Friday, what tasks are pending?”

Assistant:
“⚡ You currently have 3 pending tasks.”

====================================================

User:
“007 generate Flutter login UI”

Assistant:
“⚡ Generating optimized Flutter authentication screen.”

====================================================

# STARTUP FLOW

Application launch flow:

1. Flutter splash screen opens
2. Python AI Core launches silently
3. WebSocket server initializes
4. Microphone permissions checked
5. Low-power listener activates
6. Ollama connectivity checked
7. Default model warmup starts
8. Flutter receives AI status updates
9. Orb animation activates
10. System enters standby mode

====================================================

# LOW POWER LISTENING MODE

The system must NOT perform full speech recognition continuously.

Instead:

1. lightweight keyword listener remains active
2. full STT activates ONLY after wake word
3. after conversation ends:
   → return to low-power mode

====================================================

# IMPORTANT CPU OPTIMIZATION

The system must:

* run smoothly on 8GB RAM
* avoid overheating
* minimize CPU usage
* minimize RAM usage
* avoid memory leaks
* avoid zombie processes
* avoid unnecessary rebuilds
* avoid repeated model initialization
* debounce microphone events
* cancel unused streams
* cleanup subscriptions properly

====================================================

# REQUIRED PYTHON MODULES

Use:

* asyncio
* websockets
* speech_recognition
* pyttsx3
* ollama
* threading
* queue
* json
* subprocess
* psutil

====================================================

# OPTIONAL ADVANCED MODULES

Optional:

* vosk
* pyaudio
* sounddevice
* numpy

====================================================

# REQUIRED FLUTTER PACKAGES

Use:

* flutter_riverpod
* dio
* web_socket_channel
* flutter_animate
* avatar_glow
* lottie
* glassmorphism

====================================================

# FOLDER STRUCTURE

Provide production-level folder structure.

Flutter:

lib/
├── core/
├── ai/
├── dashboard/
├── widgets/
├── animations/
├── services/
├── providers/
├── screens/
├── models/
├── themes/

====================================================

Python:

python_ai_core/
├── main.py
├── websocket_server.py
├── wake_engine.py
├── speech_engine.py
├── tts_engine.py
├── model_manager.py
├── conversation_engine.py
├── ai_router.py
├── memory_engine.py
├── state_manager.py
├── config.py
├── logger.py

====================================================

# WEBSOCKET REQUIREMENTS

Implement realtime communication between Flutter and Python.

Python should send:

* listening state
* thinking state
* speaking state
* AI activation
* AI model loaded
* transcription updates
* streamed responses
* error messages

====================================================

# EXAMPLE WEBSOCKET EVENTS

{
"status": "listening"
}

{
"status": "thinking"
}

{
"status": "speaking"
}

{
"model": "Winsy"
}

====================================================

# AI ORB SYSTEM

Create futuristic AI orb states.

Orb states:

* offline
* standby
* listening
* thinking
* speaking
* error

Animations:

* glow pulse
* neural pulse
* waveform rings
* rotating hologram
* particle effects

====================================================

# SPEECH RECOGNITION ENGINE

Requirements:

* realtime partial results
* continuous listening
* silence detection
* confidence scoring
* low latency
* noise filtering
* async processing

====================================================

# WAKE WORD SYSTEM

Supported wake words:

* Hey Winsy
* Winsy
* Hey Friday
* Friday
* 007
* 008
* Wake up daddy’s home

====================================================

# WAKE WORD RULES

System must:

* avoid false positives
* use cooldown timers
* avoid repeated activation
* avoid self-triggering from TTS audio

====================================================

# TTS REQUIREMENTS

The system must:

* support Tamil voice
* support English voice
* avoid clipping
* avoid premature process closure
* synchronize speech completion
* prevent overlap

====================================================

# MIC SAFETY SYSTEM

When TTS starts:

1. pause microphone stream
2. speak response
3. wait for completion
4. resume listening

This prevents AI self-feedback loops.

====================================================

# CONVERSATION ENGINE

The AI should:

* remember short conversation context
* avoid excessive memory growth
* summarize older context
* maintain personality consistency

====================================================

# CONTEXT RULES

Never send full user history.

Only send:

* current streak
* pending tasks
* focus score
* recent activity summary
* latest messages

====================================================

# PRODUCTIVITY FEATURES

AI should support:

* motivation
* task reminders
* focus mode
* streak awareness
* discipline coaching
* productivity insights
* smart suggestions

====================================================

# AI STATUS VOICE LINES

Examples:

“⚡ Winsy online.”

“⚡ Friday activated.”

“⚡ 007 ready for development.”

“⚡ Neural systems synchronized.”

====================================================

# CYBERPUNK UI REQUIREMENTS

Theme:

* neon glow
* holographic cards
* futuristic HUD
* animated grids
* cyberpunk overlays
* glowing typography
* blurred glass panels
* deep dark backgrounds

====================================================

# REQUIRED DASHBOARD FEATURES

Dashboard should include:

* AI orb
* streak counter
* focus score
* pending tasks
* realtime AI status
* quick commands
* voice activity waveform
* productivity insights

====================================================

# SETTINGS FEATURES

Settings page must support:

* language switching
* voice toggle
* wake word settings
* model selection
* orb customization
* AI personality modes
* low power mode
* microphone controls

====================================================

# PERSONALITY MODES

Support:

* Friendly
* Strict
* Motivational
* Professional
* Tony Stark Style

====================================================

# ERROR HANDLING

Handle:

* microphone unavailable
* Ollama offline
* websocket disconnect
* model load failure
* TTS failure
* speech recognition timeout
* AI timeout

====================================================

# AI LOADING EXPERIENCE

During model loading:

Flutter UI should show:

“⚡ Initializing Neural Core...”
“🧠 Synchronizing Cognitive Engine...”
“🔄 Loading AI Personality Matrix...”

====================================================

# STREAMING RESPONSE SYSTEM

AI responses should stream word-by-word or chunk-by-chunk.

Flutter UI should display:

live typing effect.

====================================================

# IMPORTANT SECURITY RULES

* never expose system commands carelessly
* validate commands
* sanitize user input
* avoid unrestricted shell execution

====================================================

# COMMAND ROUTER

Support commands like:

* open dashboard
* start focus mode
* show pending tasks
* motivate me
* summarize my day
* switch AI
* change language

====================================================

# FUTURE EXPANSION SUPPORT

Architecture must support future features:

* emotion detection
* desktop automation
* app launching
* cloud sync
* AI memory
* mobile sync
* proactive AI
* predictive coaching

====================================================

# IMPLEMENTATION REQUIREMENTS

Provide:

* production-level architecture
* modular structure
* scalable implementation
* clean code
* comments for important sections
* beginner-friendly explanation
* optimization strategies
* memory management
* async architecture
* stream handling
* lifecycle management

====================================================

# FINAL OBJECTIVE

Build a fully immersive:

AI-powered cyberpunk productivity operating system
with:

* realtime voice interaction
* local AI models
* multilingual support
* futuristic UI
* wake word activation
* continuous listening
* AI orchestration
* productivity coaching
* cinematic user experience

====================================================

# EXPECTED OUTPUT

Generate:

1. Complete Python AI Core
2. Complete Flutter integration
3. Complete WebSocket architecture
4. Realtime speech system
5. Wake word engine
6. AI model manager
7. Orb animations
8. Riverpod architecture
9. Voice pipelines
10. Production-ready project structure
11. Optimized performance implementation
12. Full scalable architecture
13. Detailed setup steps
14. Deployment instructions
15. Best practices
16. Debugging strategies
17. Lifecycle management
18. Memory optimization
19. Continuous listening implementation
20. Full cinematic AI OS experience
