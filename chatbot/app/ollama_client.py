import httpx
from app.config import settings


async def check_ollama() -> bool:
    try:
        async with httpx.AsyncClient(timeout=5.0) as client:
            resp = await client.get(f"{settings.ollama_url}/")
            return resp.status_code == 200
    except Exception:
        return False


async def pull_model(model_name: str) -> bool:
    try:
        async with httpx.AsyncClient(timeout=300.0) as client:
            resp = await client.post(
                f"{settings.ollama_url}/api/pull",
                json={"name": model_name},
            )
            return resp.status_code == 200
    except Exception:
        return False


async def generate_response(prompt: str, context: str = "") -> str:
    system_prompt = """You are an AI assistant for a Site Reliability Engineer's portfolio.
Answer questions about the engineer's experience, skills, and projects.
Be concise, professional, and technically accurate.
If you don't know something, say so honestly.
Use the provided context to give accurate answers."""

    full_prompt = f"{system_prompt}\n\n"
    if context:
        full_prompt += f"Context from portfolio:\n{context}\n\n"
    full_prompt += f"Question: {prompt}\n\nAnswer:"

    try:
        async with httpx.AsyncClient(timeout=60.0) as client:
            resp = await client.post(
                f"{settings.ollama_url}/api/generate",
                json={
                    "model": settings.model_name,
                    "prompt": full_prompt,
                    "stream": False,
                    "options": {
                        "temperature": settings.temperature,
                        "num_predict": settings.max_tokens,
                    },
                },
            )
            if resp.status_code == 200:
                data = resp.json()
                return data.get("response", "I could not generate a response.")
            return "Error: Could not connect to the language model."
    except httpx.TimeoutException:
        return "Error: The request timed out. The model may be loading."
    except Exception as e:
        return f"Error: {str(e)}"
