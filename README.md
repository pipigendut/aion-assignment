# Aion Assignment - Document Query System

A simplified **Retrieval-Augmented Generation (RAG)** application built with Ruby on Rails. This system allows users to ingest documents (PDF, TXT), split them into searchable chunks, and query them using keyword matching to retrieve relevant information.

## 🚀 Features

- **Document Ingestion**: Support for `.pdf` and `.txt` files.
- **Automated Chunking**: Documents are split into manageable text segments for better retrieval granularity.
- **Keyword-based Retrieval**: Fast lookup of relevant document sections using term frequency scoring.
- **Source Attribution**: Every answer includes references to the original document and chunk index.

---

## 🛠️ Setup & Installation

### Prerequisites

- **Ruby 3.4.2**
- **Rails 8.0.1**
- **PostgreSQL 16+**

### Configuration

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd aion-assignment
   ```

2. **Install dependencies**:
   ```bash
   bundle install
   ```

3. **Environment Setup**:
   Copy the example environment file and update your database credentials:
   ```bash
   cp .env.example .env
   # Edit .env with your PostgreSQL username and password
   ```

4. **Database Initialization**:
   ```bash
   rake db:create
   rake db:migrate
   ```

### Running the Application

Start the Rails server:
```bash
bin/rails server
```
The API will be available at `http://localhost:3000`.

### 📖 Interactive API Documentation
Once the server is running, you can access the **Swagger UI** to test the API endpoints interactively:
- URL: `http://localhost:3000/api-docs`

---

## 🏗️ Core Architecture

The system follows a modular service-oriented architecture:

### 1. Ingestion (`IngestionService`)
Coordinates the end-to-end process of reading a file, extracting text (using `pdf-reader` for PDFs), and initiating the chunking process.

### 2. Chunking (`ChunkingService`)
Processes raw text into segments. Currently uses a word-count based strategy to ensure chunks are small enough for precise retrieval while maintaining some context.

### 3. Retrieval (`RetrievalService`)
Implements a keyword-matching algorithm. It:
- Normalizes the query and document text.
- Filters out common "stopwords" (e.g., "the", "is", "at").
- Scores chunks based on how many query keywords they contain.
- Returns the top 3 most relevant matches.

### 4. Answer Construction (`AnswerBuilder`)
Aggregates the retrieved chunks into a coherent response and highlights the matching keywords for better user visibility.

---

## ⚖️ Trade-offs & Technical Choices

### Keyword Matching vs. Semantic Search
- **Choice**: Used a custom keyword frequency scoring algorithm instead of Vector Embeddings.
- **Reasoning**: This eliminates the dependency on external LLM APIs (like OpenAI) or specialized vector databases (like pgvector), making the system zero-dependency and easy to run locally.
- **Trade-off**: It cannot handle synonyms or "concept-based" queries (e.g., a query for "automobile" might miss a chunk that only uses the word "car").

### Simplified Chunking
- **Choice**: Fixed-size chunking based on word count.
- **Reasoning**: Simple to implement and prevents "context diluting" that happens with very large chunks.
- **Trade-off**: Doesn't account for sentence or paragraph boundaries, which might occasionally split a thought in half.

### Synchronous Processing
- **Choice**: Processing ingestion and queries synchronously.
- **Reasoning**: Sufficient for the current scale and simplifies the API flow.
- **Trade-off**: For very large PDFs, the ingestion request might time out. In a production system, this would be moved to a background job (Sidekiq/SolidQueue).

---

## 📡 API Endpoints

### Documents
- `GET /documents`: List all ingested documents.
- `POST /documents`: Upload a new document (`multipart/form-data` with a `file` field).
- `DELETE /documents/:id`: Delete a document and its chunks.

### Query
- `POST /query`: Ask a question about the ingested documents.
  - **Body**: `{ "query": "your question here" }`
