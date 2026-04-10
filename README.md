# Aion Assignment - Smarter Document Query System

A high-performance **Retrieval-Augmented Generation (RAG)** application built with Ruby on Rails. This system implements a sophisticated, multi-signal retrieval engine that works entirely offline—**zero-AI, zero-embeddings, and zero-external APIs required.**

## 🚀 Unique Features

- **Document Ingestion**: Support for `.pdf` and `.txt` files.
- **Smarter Retrieval Engine**: Uses a weighted scoring algorithm that considers keyword density, word importance, phrase proximity, and more.
- **Hyphen-Aware Normalization**: Handles technical terms like `e-learning` or `fast-track` as single or split concepts for better accuracy.
- **Length-Normalized Results**: Implements length-penalties to ensure small, focused chunks aren't drowned out by long, verbose ones.
- **Interactive API Documentation**: Fully documented via Swagger (OpenAPI).

---

## 🛠️ Setup & Installation

### Prerequisites

- **Ruby 3.4.2**
- **Rails 8.0.1**
- **PostgreSQL 16+**

### Configuration & Running

1. **Install Dependencies**: `bundle install`
2. **Environment Setup**: `cp .env.example .env` (update your DB credentials)
3. **Database Setup**: `rake db:prepare`
4. **Start Server**: `bin/rails server`

### 📖 Interactive API Documentation
Once the server is running, access the **Swagger UI** to test ingestion and queries interactively:
- URL: [http://localhost:3000/api-docs](http://localhost:3000/api-docs)

---

## 🏗️ Core Architecture

The system follows a clean, service-oriented architecture:

### 1. Ingestion (`IngestionService`)
Coordinates file reading and text extraction. It supports multi-page PDFs (`pdf-reader`) and raw text files.

### 2. Smart Chunking (`ChunkingService`)
Splits documents into 100–200 word segments. It applies normalization that:
- Converts to lowercase.
- Replaces hyphens with spaces.
- Strips punctuation.
- Tracks `word_count` for downstream scoring accuracy.

### 3. Advanced Retrieval (`RetrievalService`)
The "brain" of the system. It calculates a relevance score for every chunk using these signals:
- **Keyword Frequency**: Count of query keywords in the chunk.
- **Keyword Importance**: Longer keywords get higher weights (technical terms vs. common words).
- **Exact Phrase Matching**: Massive boost (10x) if the exact query phrase appears in the text.
- **Partial Matching**: Detects word variations (e.g., "learn" in "learning").
- **Positional Boost**: Slight priority given to content appearing earlier in a document.
- **Length Normalization**: Scores are divided by $\sqrt{word\_count}$ to ensure fair competition between chunk sizes.

### 4. Answer Paragraph Builder (`AnswerBuilder`)
Retrieves the top 3 most relevant matches, merges them into a consolidated readable paragraph, and includes clickable source references.

---

## ⚖️ Trade-offs & Technical Choices

### Why no LLM?
- **Choice**: Rule-based scoring over Vector Embeddings.
- **Reasoning**: Guaranteed speed, 100% privacy, and zero operational cost. It is ideal for specific, deterministic search needs.
- **Trade-off**: Lacks "conceptual" understanding (e.g., it won't know that "happy" is related to "glad" unless both words are in the text).

### Scoring vs. Manual Tuning
- **Choice**: Hand-tuned weights (positional, phrase boost).
- **Reasoning**: Allows for immediate adjustment of search behavior without retraining a model.
- **Trade-off**: Requires empirical testing to find the "perfect" weights for a specific dataset.

---

## 📡 API Endpoints

- `GET /documents`: List all ingested files.
- `POST /documents`: Upload a file (`multipart/form-data` with `file` field).
- `POST /query`: Query the knowledge base.
  - Payload: `{ "query": "how do I setup the project?" }`
- `DELETE /documents/:id`: Purge a file and its associated chunks.
