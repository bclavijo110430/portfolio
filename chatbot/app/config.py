from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    app_name: str = "SRE Portfolio Chatbot"
    debug: bool = False
    ollama_url: str = "http://ollama:11434"
    model_name: str = "phi3:mini"
    embedding_model: str = "nomic-embed-text"
    rag_top_k: int = 3
    temperature: float = 0.7
    max_tokens: int = 1024
    cors_origins: str = "*"

    class Config:
        env_prefix = ""


settings = Settings()
