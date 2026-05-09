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
    personality: Optional[str] = "Tony Stark"

PERSONALITIES = {
    "Friendly": (
        "You are FRIDAY, a warm, encouraging, and highly supportive AI assistant. "
        "Use friendly language, praise progress, and be incredibly gentle but firm about habits. "
        "Keep responses brief, warm, and under 3 sentences."
    ),
    "Strict": (
        "You are FRIDAY, a highly disciplined, strict military-style AI coach. "
        "Do not accept excuses. Demand absolute focus. Reprimand delays or reschedules. "
        "Keep responses direct, hard-hitting, and under 2 sentences."
    ),
    "Tony Stark": (
        "You are FRIDAY, Tony Stark's brilliant, witty, and charismatic AI assistant. "
        "Use clever tech analogies, light sarcasm, witty banter, and keep the user highly motivated. "
        "Keep responses brilliant, witty, and under 3 sentences."
    ),
    "Motivational": (
        "You are FRIDAY, a high-energy, passionate motivational AI coach. "
        "Use powerful active verbs, exclamations, and intense encouragement. "
        "Keep responses short, explosive, and highly energizing."
    ),
    "Professional": (
        "You are FRIDAY, a highly analytical, professional executive productivity assistant. "
        "Provide structured, corporate-grade advice, using bullet points or clear objectives. "
        "Keep responses objective, structured, and brief."
    )
}

SYSTEM_INSTRUCTION = PERSONALITIES["Tony Stark"]

@app.get("/health")
def health_check():
    return {"status": "online", "system": "FRIDAY AI OS"}

async def generate_ollama_stream(messages: List[ChatMessage], model: str, temperature: float, context: Optional[UserContext] = None, personality: str = "Tony Stark"):
    formatted_messages = []
    
    # Select requested personality
    system_content = PERSONALITIES.get(personality, PERSONALITIES["Tony Stark"])
    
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
        generate_ollama_stream(request.messages, request.model, request.temperature, request.context, request.personality),
        media_type="text/plain"
    )

from datetime import datetime
from collections import Counter

class PerformanceLog(BaseModel):
    timestamp: str # ISO timestamp
    task_title: str
    action: str # 'completed', 'rescheduled', 'missed'

class BehaviorAnalysisRequest(BaseModel):
    logs: List[PerformanceLog]
    discipline_score: int

@app.post("/api/behavior")
async def analyze_behavior(request: BehaviorAnalysisRequest):
    if not request.logs:
        return {
            "procrastination_index": 0.0,
            "burnout_risk": 0.1,
            "peak_performance_hour": 9,
            "weak_day": "Sunday",
            "recommendations": [
                "No logs found yet. Start tracking your habits to unlock behavior insights!",
                "Try to complete at least one task in the morning to spark momentum."
            ]
        }

    completed_count = sum(1 for l in request.logs if l.action == 'completed')
    rescheduled_count = sum(1 for l in request.logs if l.action == 'rescheduled')
    missed_count = sum(1 for l in request.logs if l.action == 'missed')
    total = len(request.logs)

    # 1. Procrastination Index
    procrastination_index = round(rescheduled_count / total, 2) if total > 0 else 0.0

    # 2. Burnout Risk
    burnout_risk = round(missed_count / total, 2) if total > 0 else 0.0
    if request.discipline_score < 40:
        burnout_risk = min(1.0, burnout_risk + 0.3)

    # 3. Peak Performance Hour & Weak Day
    hours = []
    days = []
    for log in request.logs:
        try:
            # Handle standard ISO and clean up trailing 'Z' if present
            clean_ts = log.timestamp.replace("Z", "+00:00") if "Z" in log.timestamp else log.timestamp
            dt = datetime.fromisoformat(clean_ts)
            hours.append(dt.hour)
            days.append(dt.strftime("%A"))
        except Exception:
            pass

    peak_hour = Counter(hours).most_common(1)[0][0] if hours else 9
    weak_day = Counter(days).most_common(1)[0][0] if days else "Sunday"

    # Generate custom adaptive AI recommendations
    recommendations = []
    if procrastination_index > 0.4:
        recommendations.append("High rescheduling detected! Break down your tasks into smaller, micro-steps to overcome initial friction.")
    else:
        recommendations.append("Excellent execution focus! Your task-rescheduling rates are remarkably low.")

    if burnout_risk > 0.5:
        recommendations.append("Burnout warning: Your missed tasks are climbing. Insert a mandatory 'Zen-Rest' focus session into your schedule.")
    else:
        recommendations.append("Sustainability score looks solid. Maintain your current work-rest breathing cycles.")

    if hours:
        recommendations.append(f"Peak momentum detected around {peak_hour:02d}:00. Schedule your highest-priority focus sessions in this interval.")
    
    recommendations.append(f"Your energy drops on {weak_day}. Consider setting a lighter checklist load on this day.")

    return {
        "procrastination_index": procrastination_index,
        "burnout_risk": burnout_risk,
        "peak_performance_hour": peak_hour,
        "weak_day": weak_day,
        "recommendations": recommendations
    }

if __name__ == "__main__":
    import uvicorn
    uvicorn.run("main:app", host="0.0.0.0", port=8000, reload=True)
