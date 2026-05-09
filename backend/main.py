import asyncio
import logging
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import StreamingResponse
from pydantic import BaseModel
from typing import List, Optional
import ollama

# Configure Logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger("FRIDAY-OS")

app = FastAPI(title="FRIDAY AI Discipline OS Backend", version="1.0.0")

# Enable CORS for Flutter Client App
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

class TaskInfo(BaseModel):
    title: str
    status: str # 'completed', 'pending'

class HabitInfo(BaseModel):
    title: str
    streak: int

class UserContext(BaseModel):
    tasks: Optional[List[TaskInfo]] = []
    habits: Optional[List[HabitInfo]] = []
    discipline_score: Optional[int] = 100

class ChatMessage(BaseModel):
    role: str # 'user', 'assistant', 'system'
    content: str

class ChatRequest(BaseModel):
    messages: List[ChatMessage]
    model: Optional[str] = "gemma2:2b" # Default lightweight model
    temperature: Optional[float] = 0.7
    context: Optional[UserContext] = None

SYSTEM_INSTRUCTION = (
    "You are FRIDAY (Female Replacement Intelligent Digital Assistant Youth), "
    "Tony Stark's highly advanced AI assistant. You are now the user's primary "
    "AI Discipline & Productivity Coach. Your tone is witty, brilliant, concise, "
    "and highly motivating. Enforce strict productivity guardrails. "
    "Provide clear, actionable advice. Keep answers under 4 sentences unless specifically asked."
)

@app.get("/health")
def health_check():
    return {"status": "online", "system": "FRIDAY AI OS"}

async def generate_ollama_stream(messages: List[ChatMessage], model: str, temperature: float, context: Optional[UserContext] = None):
    formatted_messages = []
    
    # Base system prompt
    system_content = SYSTEM_INSTRUCTION
    
    # Inject real-time task and habit context if available
    if context:
        system_content += "\n\n[USER CURRENT REAL-TIME PERFORMANCE CONTEXT]:"
        system_content += f"\n- Current Discipline Score: {context.discipline_score}/100"
        
        if context.habits:
            system_content += "\n- Active Habits & Streaks:"
            for h in context.habits:
                system_content += f"\n  * '{h.title}': {h.streak} days streak"
                
        if context.tasks:
            system_content += "\n- Today's Checklist Tasks:"
            for t in context.tasks:
                system_content += f"\n  * '{t.title}' [Status: {t.status.upper()}]"
                
        system_content += (
            "\n\nProactively advise the user on which pending tasks to complete, warn them if high streaks "
            "are at risk, or motivate them based on their discipline score. Be direct, brilliant, and concise."
        )

    formatted_messages.append({"role": "system", "content": system_content})
    
    for msg in messages:
        if msg.role != 'system':
            formatted_messages.append({"role": msg.role, "content": msg.content})

    try:
        client = ollama.AsyncClient()
        response_stream = await client.chat(
            model=model,
            messages=formatted_messages,
            options={"temperature": temperature},
            stream=True
        )
        async for chunk in response_stream:
            content = chunk.get("message", {}).get("content", "")
            if content:
                yield content
    except Exception as e:
        logger.error(f"Error communicating with local Ollama instance: {e}")
        yield f"ERROR: Local Ollama instance is unreachable. Please make sure Ollama is running and model '{model}' is pulled."

@app.post("/api/chat")
async def chat_endpoint(request: ChatRequest):
    return StreamingResponse(
        generate_ollama_stream(request.messages, request.model, request.temperature, request.context),
        media_type="text/plain"
    )

class BehaviorStats(BaseModel):
    completion_rate: float
    current_streak: int
    total_completed: int
    pending_count: int
    weak_day_candidate: Optional[str] = "Monday"

class AnalysisRequest(BaseModel):
    stats: BehaviorStats
    model: Optional[str] = "gemma2:2b"

@app.post("/api/analyze")
async def analyze_behavior(request: AnalysisRequest):
    stats = request.stats
    
    # Advanced Heuristics Calculations
    procrastination_index = int((stats.pending_count / max(1, stats.total_completed + stats.pending_count)) * 100)
    
    burnout_risk = 10
    if stats.current_streak > 14 and stats.completion_rate > 0.85:
        burnout_risk = 65 # High streak with sustained high compliance signals fatigue
    elif stats.completion_rate < 0.35 and stats.pending_count > 4:
        burnout_risk = 20 # Low completion, low burnout, high procrastination
        
    system_prompt = (
        "You are FRIDAY, Tony Stark's AI assistant. You are an expert behavioral and productivity analyst. "
        "Analyze the following user performance metrics and provide a witty, brilliant, "
        "and direct behavior reflection and action plan. Keep it under 3 sentences."
    )
    
    user_prompt = (
        f"Metrics:\n"
        f"- Completion Rate: {stats.completion_rate * 100}%\n"
        f"- Streak: {stats.current_streak} days\n"
        f"- Total Completed: {stats.total_completed}\n"
        f"- Pending Tasks: {stats.pending_count}\n"
        f"- Procrastination Index: {procrastination_index}%\n"
        f"- Burnout Risk: {burnout_risk}%\n"
        f"- Weakest Day: {stats.weak_day_candidate}"
    )
    
    ai_reflection = "No data recorded yet. Let's start ticking off those habits to generate your behavior map!"
    try:
        client = ollama.AsyncClient()
        response = await client.chat(
            model=request.model,
            messages=[
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": user_prompt}
            ],
            options={"temperature": 0.5}
        )
        ai_reflection = response.get("message", {}).get("content", "").strip()
    except Exception as e:
        logger.error(f"Error generating AI reflection: {e}")

    return {
        "procrastination_index": procrastination_index,
        "burnout_risk": burnout_risk,
        "weak_day": stats.weak_day_candidate,
        "ai_reflection": ai_reflection,
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
