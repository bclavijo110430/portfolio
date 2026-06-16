import logging
from typing import AsyncGenerator

import httpx

from app.circuit_breaker import CircuitBreakerOpenError, ollama_circuit_breaker
from app.config import settings
from app.memory import ConversationMemory, format_history_for_prompt
from app.rag import get_relevant_context

logger = logging.getLogger(__name__)

SYSTEM_PROMPT = """You are an AI assistant for a Site Reliability Engineer's professional portfolio.

Your role:
- Answer questions about the engineer's experience, skills, and projects
- Provide information about SRE practices, reliability engineering, and DevOps
- Be professional, concise, and technically accurate
- If you don't know something, say so honestly

Guidelines:
- Use the provided context to give accurate, specific answers
- Reference specific projects and metrics when available
- Keep responses concise (2-4 sentences unless more detail is requested)
- Use technical terminology appropriate for an SRE audience
- Do not fabricate information not present in the context

Context from portfolio:
{context}

Conversation history:
{history}

You are a helpful AI assistant. Respond naturally to the user's question."""


async def _call_ollama(prompt: str, stream: bool = False):
    """Call Ollama with circuit breaker protection."""
    async def _make_call():
        async with httpx.AsyncClient(timeout=60.0) as client:
            resp = await client.post(
                f"{settings.ollama_url}/api/generate",
                json={
                    "model": settings.model_name,
                    "prompt": prompt,
                    "stream": stream,
                    "options": {
                        "temperature": settings.temperature,
                        "num_predict": settings.max_tokens,
                        "top_p": 0.9,
                        "repeat_penalty": 1.1,
                    },
                },
            )
            return resp

    return await ollama_circuit_breaker.call(_make_call)


async def generate_response(
    message: str,
    session_id: str = "default",
    memory: ConversationMemory = None,
) -> str:
    if memory is None:
        from app.memory import memory as default_memory
        memory = default_memory

    context = get_relevant_context(message)
    history = memory.get_history(session_id)
    history_text = format_history_for_prompt(history)

    prompt = SYSTEM_PROMPT.format(
        context=context,
        history=history_text if history_text else "No previous conversation.",
    )
    prompt += f"\n\nUser: {message}\n\nAssistant:"

    memory.add_message(session_id, "user", message)

    try:
        resp = await _call_ollama(prompt, stream=False)

        if resp.status_code == 200:
            data = resp.json()
            response = data.get("response", "I could not generate a response.")
            memory.add_message(session_id, "assistant", response)
            return response
        else:
            logger.error(f"Ollama returned status {resp.status_code}")
            return "Error: The language model returned an unexpected response."

    except CircuitBreakerOpenError as e:
        logger.warning(f"Circuit breaker open: {e}")
        return "Service temporarily unavailable. The AI model is recovering from errors. Please try again in a moment."
    except httpx.TimeoutException:
        logger.warning("Ollama request timed out")
        return "Error: The request timed out. The model may be loading. Please try again."
    except httpx.ConnectError:
        logger.error("Cannot connect to Ollama")
        return "Error: Cannot connect to the language model service. Please check if Ollama is running."
    except Exception as e:
        logger.exception(f"Unexpected error: {e}")
        return f"Error: An unexpected error occurred. Please try again later."


async def generate_streaming_response(
    message: str,
    session_id: str = "default",
    memory: ConversationMemory = None,
) -> AsyncGenerator[str, None]:
    if memory is None:
        from app.memory import memory as default_memory
        memory = default_memory

    context = get_relevant_context(message)
    history = memory.get_history(session_id)
    history_text = format_history_for_prompt(history)

    prompt = SYSTEM_PROMPT.format(
        context=context,
        history=history_text if history_text else "No previous conversation.",
    )
    prompt += f"\n\nUser: {message}\n\nAssistant:"

    memory.add_message(session_id, "user", message)
    full_response = ""

    try:
        # Check circuit breaker state before streaming
        if ollama_circuit_breaker.state.value == "open":
            yield "Service temporarily unavailable. The AI model is recovering from errors."
            return

        async with httpx.AsyncClient(timeout=120.0) as client:
            async with client.stream(
                "POST",
                f"{settings.ollama_url}/api/generate",
                json={
                    "model": settings.model_name,
                    "prompt": prompt,
                    "stream": True,
                    "options": {
                        "temperature": settings.temperature,
                        "num_predict": settings.max_tokens,
                        "top_p": 0.9,
                        "repeat_penalty": 1.1,
                    },
                },
            ) as resp:
                if resp.status_code != 200:
                    await ollama_circuit_breaker._on_failure()
                    yield "Error: The language model returned an unexpected response."
                    return

                async for line in resp.aiter_lines():
                    if line:
                        import json
                        try:
                            data = json.loads(line)
                            token = data.get("response", "")
                            done = data.get("done", False)

                            if token:
                                full_response += token
                                yield token

                            if done:
                                break
                        except json.JSONDecodeError:
                            continue

        # Record success for circuit breaker
        await ollama_circuit_breaker._on_success()
        memory.add_message(session_id, "assistant", full_response)

    except httpx.TimeoutException:
        await ollama_circuit_breaker._on_failure()
        yield "Error: The request timed out."
    except httpx.ConnectError:
        await ollama_circuit_breaker._on_failure()
        yield "Error: Cannot connect to the language model service."
    except Exception as e:
        logger.exception(f"Streaming error: {e}")
        await ollama_circuit_breaker._on_failure()
        yield "Error: An unexpected error occurred."
