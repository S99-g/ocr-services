# OCR Service

A privacy-first OCR microservice built with FastAPI, PyTesseract, and PostgreSQL. Processes images and PDFs with redaction support, layout extraction, table detection, and full-text search.

## Features

- ✅ Image and PDF processing
- ✅ Text layer detection for PDFs (bypasses OCR when possible)
- ✅ Preprocessing: orientation, deskew, denoise, threshold
- ✅ Structured layout extraction (blocks/lines/words)
- ✅ Table detection (OpenCV)
- ✅ Key-value pair extraction
- ✅ PII redaction (Aadhaar, PAN, email, phone)
- ✅ Full-text search (PostgreSQL FTS)
- ✅ Artifact generation (hOCR, searchable PDF)
- ✅ Multi-language support

## Prerequisites

- Python 3.11+
- PostgreSQL 12+
- Tesseract OCR (https://github.com/tesseract-ocr/tesseract)
- Poppler (for PDF to image conversion, optional)

### Windows Setup

1. **Install Tesseract OCR:**
   - Download from: https://github.com/UB-Mannheim/tesseract/wiki
   - Install to `C:\Program Files\Tesseract-OCR\`
   - Add to PATH or set `TESSERACT_CMD` in `.env`

2. **Install Poppler (optional):**
   - Download from: https://github.com/oschwartz10612/poppler-windows/releases
   - Extract to `C:\tools\poppler-24.08.0\`
   - Set `POPPLER_PATH` in `.env`

3. **PostgreSQL:**
   - Install PostgreSQL from https://www.postgresql.org/download/windows/
   - Create database: `CREATE DATABASE ocdb;`

## Installation

1. **Clone repository:**
   ```powershell
   git clone <repository-url>
   cd ocr_service
   ```

2. **Create virtual environment:**
   ```powershell
   python -m venv venv
   .\venv\Scripts\Activate.ps1
   ```

3. **Install dependencies:**
   ```powershell
   pip install -r requirements.txt
   ```

4. **Configure environment:**
   ```powershell
   Copy-Item .env.example .env
   # Edit .env with your database URL and paths
   ```

5. **Setup database:**
   ```sql
   -- Connect to PostgreSQL
   CREATE DATABASE ocdb;
   
   -- Run migrations (if using Alembic) or create tables manually
   -- For now, tables will be created automatically via SQLAlchemy
   ```

6. **Run database migrations:**
   ```sql
   -- One-time SQL (run in psql or pgAdmin)
   ALTER TABLE ocr_pages
     ADD COLUMN IF NOT EXISTS page_layout jsonb,
     ADD COLUMN IF NOT EXISTS text_tsv tsvector
       GENERATED ALWAYS AS (to_tsvector('simple', text)) STORED;
   
   ALTER TABLE documents
     ADD COLUMN IF NOT EXISTS entities jsonb;
   ```

## Running the Service

### Windows (PowerShell)

```powershell
.\run.ps1
```

Or manually:
```powershell
python -m uvicorn app.main:app --host 0.0.0.0 --port 8003 --reload
```

### Linux/Mac

```bash
uvicorn app.main:app --host 0.0.0.0 --port 8003 --reload
```

The API will be available at:
- API: http://localhost:8003
- Docs: http://localhost:8003/docs
- ReDoc: http://localhost:8003/redoc

## Usage Examples

### Parse an Image

```powershell
$file = Get-Item "sample.jpg"
$options = '{"detect_orientation":true,"deskew":true,"tables":"auto","kv":true}'
Invoke-RestMethod -Uri "http://localhost:8003/api/parse" -Method Post -Form @{
    file = $file
    languages = "eng"
    options = $options
}
```

### Parse a PDF

```powershell
$file = Get-Item "document.pdf"
$options = '{"detect_orientation":true,"deskew":true,"tables":"opencv","kv":true,"return_hocr":true,"return_pdf":true}'
Invoke-RestMethod -Uri "http://localhost:8003/api/parse" -Method Post -Form @{
    file = $file
    languages = "eng+hin"
    options = $options
}
```

### Get Document

```powershell
Invoke-RestMethod -Uri "http://localhost:8003/api/documents/1"
```

### Search Documents

```powershell
Invoke-RestMethod -Uri "http://localhost:8003/api/search?q=search+term"
```

## Testing

Run tests:
```powershell
pytest tests/
```

## Project Structure

```
ocr_service/
├── app/
│   ├── main.py              # FastAPI app
│   ├── routes/              # API endpoints
│   ├── core/                # Config, DB, models
│   ├── vision/              # OCR pipeline
│   ├── storage/             # File management
│   └── tasks/               # Background tasks (placeholder)
├── media/                   # Uploads and artifacts
├── tests/                   # Test files
├── docs/                    # Documentation
├── requirements.txt
├── .env.example
└── run.ps1                  # Windows startup script
```

## Configuration

See `.env.example` for configuration options:

- `DATABASE_URL`: PostgreSQL connection string
- `TESSERACT_CMD`: Path to Tesseract executable (Windows)
- `POPPLER_PATH`: Path to Poppler binaries (Windows)
- `MEDIA_DIR`: Directory for uploads and artifacts
- `API_KEY`: API key for authentication (optional)
- `REDACT_DEFAULT`: Enable redaction by default (true/false)
- `REDACT_PATTERNS`: Comma-separated list of patterns to redact

## API Documentation

See [docs/API.md](docs/API.md) for detailed API documentation.

## Architecture

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for architecture details.

## License

[Add your license here]

