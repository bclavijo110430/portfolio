from pydantic import BaseModel, Field


class ChatRequest(BaseModel):
    message: str = Field(..., min_length=1, max_length=2000, description="User message")
    session_id: str = Field(default="default", description="Session identifier for conversation memory")


class ChatResponse(BaseModel):
    response: str
    sources: list[str] = []
    model: str = ""


class HealthResponse(BaseModel):
    status: str
    model: str
    ollama_connected: bool
    documents_loaded: int


class RAGQueryResponse(BaseModel):
    query: str
    results: list[dict]
    latency_ms: float