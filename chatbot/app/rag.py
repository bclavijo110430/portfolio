import logging
from pathlib import Path

from langchain_chroma import Chroma
from langchain_community.embeddings import OllamaEmbeddings
from langchain_text_splitters import RecursiveCharacterTextSplitter

from app.config import settings
from app.document_loader import PortfolioLoader

logger = logging.getLogger(__name__)

DATA_DIR = Path(__file__).parent.parent / "data"

_vectorstore = None
_retriever = None


def get_embeddings() -> OllamaEmbeddings:
    return OllamaEmbeddings(
        model=settings.embedding_model,
        base_url=settings.ollama_url,
    )


def get_vectorstore() -> Chroma:
    global _vectorstore

    if _vectorstore is None:
        persist_dir = str(DATA_DIR / "chroma")
        Path(persist_dir).mkdir(parents=True, exist_ok=True)

        embeddings = get_embeddings()

        _vectorstore = Chroma(
            collection_name="portfolio",
            embedding_function=embeddings,
            persist_directory=persist_dir,
        )

        if _vectorstore._collection.count() == 0:
            _load_documents()

    return _vectorstore


def get_retriever():
    global _retriever

    if _retriever is None:
        store = get_vectorstore()
        _retriever = store.as_retriever(
            search_type="mmr",
            search_kwargs={
                "k": settings.rag_top_k,
                "fetch_k": 10,
                "lambda_mult": 0.7,
            },
        )

    return _retriever


def _load_documents():
    loader = PortfolioLoader()
    documents = loader.load()

    text_splitter = RecursiveCharacterTextSplitter(
        chunk_size=500,
        chunk_overlap=50,
        length_function=len,
        separators=["\n\n", "\n", ". ", " "],
    )
    splits = text_splitter.split_documents(documents)

    store = get_vectorstore()
    store.add_documents(splits)
    logger.info(f"Loaded {len(splits)} document chunks into vectorstore")


def query_documents(query: str, n_results: int = None) -> list[dict]:
    if n_results is None:
        n_results = settings.rag_top_k

    store = get_vectorstore()
    results = store.similarity_search_with_score(query, k=n_results)

    docs = []
    for doc, score in results:
        docs.append({
            "text": doc.page_content,
            "metadata": doc.metadata,
            "score": float(score),
        })

    return docs


def get_document_count() -> int:
    store = get_vectorstore()
    return store._collection.count()


def get_relevant_context(query: str) -> str:
    docs = query_documents(query)
    context_parts = []
    for i, doc in enumerate(docs, 1):
        topic = doc["metadata"].get("topic", "general")
        context_parts.append(f"[{i}] ({topic}): {doc['text']}")
    return "\n\n".join(context_parts)
