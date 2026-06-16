import json
import logging
import time
from contextlib import asynccontextmanager

from fastapi import FastAPI, Request
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import StreamingResponse
from prometheus_client import Counter, Histogram, generate_latest
from prometheus_fastapi_instrumentator import Instrumentator

from app.chat_engine import generate_response, generate_streaming_response
from app.config import settings
from app.memory import memory as conversation_memory
from app.models import ChatRequest, ChatResponse, HealthResponse
from app.ollama_client import check_ollama
from app.rag import get_document_count, query_documents

logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# ========== Prometheus Metrics ==========
CHAT_REQUESTS = Counter(
    "chatbot_requests_total",
    "Total chat requests",
    ["method", "status"],
)
CHAT_LATENCY = Histogram(
    "chatbot_request_duration_seconds",
    "Chat request latency",
    ["method"],
    buckets=[0.5, 1, 2, 5, 10, 30, 60],
)
RAG_QUERIES = Counter(
    "chatbot_rag_queries_total",
    "Total RAG queries",
)
RAG_LATENCY = Histogram(
    "chatbot_rag_latency_seconds",
    "RAG query latency",
    buckets=[0.1, 0.25, 0.5, 1, 2.5],
)


@asynccontextmanager
async def lifespan(app: FastAPI):
    logger.info("Starting SRE Portfolio Chatbot...")
    logger.info(f"Model: {settings.model_name}")
    logger.info(f"Ollama URL: {settings.ollama_url}")
    yield
    logger.info("Shutting down chatbot...")


app = FastAPI(
    title=settings.app_name,
    description="SRE Portfolio Chatbot - AI-powered assistant with RAG",
    version="1.0.0",
    lifespan=lifespan,
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins.split(","),
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

Instrumentator().instrument(app).expose(app)


# ========== Health & Info ==========
@app.get("/health", response_model=HealthResponse)
async def health():
    ollama_ok = await check_ollama()
    return HealthResponse(
        status="healthy" if ollama_ok else "degraded",
        model=settings.model_name,
        ollama_connected=ollama_ok,
        documents_loaded=get_document_count(),
    )


@app.get("/metrics")
async def metrics():
    return StreamingResponse(
        iter([generate_latest()]),
        media_type="text/plain",
    )


@app.get("/documents/count")
async def document_count():
    return {"count": get_document_count()}


# ========== Chat Endpoints ==========
@app.post("/chat", response_model=ChatResponse)
async def chat(req: ChatRequest):
    start = time.time()

    response = await generate_response(
        message=req.message,
        session_id=req.session_id,
    )

    latency = time.time() - start
    CHAT_REQUESTS.labels(method="sync", status="ok").inc()
    CHAT_LATENCY.labels(method="sync").observe(latency)

    return ChatResponse(
        response=response,
        sources=[],
        model=settings.model_name,
    )


@app.post("/chat/stream")
async def chat_stream(req: ChatRequest):
    start = time.time()

    async def event_generator():
        full_response = ""
        try:
            async for token in generate_streaming_response(
                message=req.message,
                session_id=req.session_id,
            ):
                full_response += token
                yield f"data: {json.dumps({'token': token, 'done': False})}\n\n"

            yield f"data: {json.dumps({'token': '', 'done': True, 'full_response': full_response})}\n\n"
            CHAT_REQUESTS.labels(method="stream", status="ok").inc()

        except Exception as e:
            logger.exception(f"Streaming error: {e}")
            yield f"data: {json.dumps({'error': str(e), 'done': True})}\n\n"
            CHAT_REQUESTS.labels(method="stream", status="error").inc()

        latency = time.time() - start
        CHAT_LATENCY.labels(method="stream").observe(latency)

    return StreamingResponse(
        event_generator(),
        media_type="text/event-stream",
        headers={
            "Cache-Control": "no-cache",
            "Connection": "keep-alive",
            "X-Accel-Buffering": "no",
        },
    )


# ========== Session Management ==========
@app.delete("/session/{session_id}")
async def clear_session(session_id: str):
    conversation_memory.clear(session_id)
    return {"status": "cleared", "session_id": session_id}


@app.get("/session/{session_id}/history")
async def get_session_history(session_id: str):
    history = conversation_memory.get_history(session_id)
    return {"session_id": session_id, "history": history}


# ========== RAG Debug ==========
@app.post("/rag/query")
async def rag_query(req: ChatRequest):
    start = time.time()
    docs = query_documents(req.message)
    latency = time.time() - start

    RAG_QUERIES.inc()
    RAG_LATENCY.observe(latency)

    return {
        "query": req.message,
        "results": docs,
        "latency_ms": round(latency * 1000, 2),
    }
