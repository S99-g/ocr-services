# OCR Service API Test Commands

This document provides curl commands to test all available endpoints of the OCR Service API.

**Base URL:** `http://127.0.0.1:8003`  
**API Key:** `dev-local-key` (if configured in .env)

---

## 1. Health Check

**Endpoint:** `GET /health`

**Command:**
```bash
curl -X GET "http://127.0.0.1:8003/health" \
  -H "Content-Type: application/json"
```

**Expected Response:**
```json
{
  "status": "healthy"
}
```

**Verification:**
- ✅ HTTP Status: `200 OK`
- ✅ Response contains `"status": "healthy"`

---

## 2. Root Endpoint

**Endpoint:** `GET /`

**Command:**
```bash
curl -X GET "http://127.0.0.1:8003/" \
  -H "Content-Type: application/json"
```

**Expected Response:**
```json
{
  "message": "OCR Service API",
  "version": "1.0.0",
  "docs": "/docs"
}
```

**Verification:**
- ✅ HTTP Status: `200 OK`
- ✅ Response contains API version info

---

## 3. Upload and Parse Document

**Endpoint:** `POST /api/parse`

**Command:**
```bash
curl -X POST "http://127.0.0.1:8003/api/parse" \
  -H "x-api-key: dev-local-key" \
  -F "file=@/path/to/your/image.jpg" \
  -F "languages=eng" \
  -F 'options={"detect_orientation":true,"deskew":true,"tables":"auto","kv":true,"return_hocr":true,"return_pdf":true,"dpi":300,"psm":6}'
```

**Windows PowerShell:**
```powershell
$file = Get-Item "C:\path\to\your\image.jpg"
$options = '{"detect_orientation":true,"deskew":true,"tables":"auto","kv":true,"return_hocr":true,"return_pdf":true,"dpi":300,"psm":6}'
Invoke-RestMethod -Uri "http://127.0.0.1:8003/api/parse" -Method Post -Headers @{"x-api-key"="dev-local-key"} -Form @{
    file = $file
    languages = "eng"
    options = $options
}
```

**Expected Response:**
```json
{
  "document_id": 1,
  "pages": [
    {
      "page_number": 1,
      "text": "Extracted and redacted text...",
      "layout": {
        "blocks": [...],
        "tables": [...],
        "kv_pairs": [...]
      }
    }
  ],
  "hocr_url": "/api/documents/1/hocr",
  "pdf_url": "/api/documents/1/pdf"
}
```

**Verification:**
- ✅ HTTP Status: `200 OK`
- ✅ Response contains `document_id` (save this for next steps)
- ✅ Response contains `pages` array with OCR results
- ✅ If `return_hocr` or `return_pdf` were `true`, URLs should be present

**Note:** Replace `/path/to/your/image.jpg` with an actual image file path. Supported formats: JPG, PNG, PDF, etc.

---

## 4. Get Document Details

**Endpoint:** `GET /api/documents/{document_id}`

**Command:**
```bash
# Replace {document_id} with the ID from step 3
curl -X GET "http://127.0.0.1:8003/api/documents/1" \
  -H "Content-Type: application/json"
```

**Expected Response:**
```json
{
  "id": 1,
  "filename": "image.jpg",
  "content_type": "image/jpeg",
  "language_hint": "eng",
  "entities": {},
  "created_at": "2025-11-06T12:00:00",
  "pages": [
    {
      "page_number": 1,
      "text": "Extracted text...",
      "layout": {...}
    }
  ],
  "hocr_url": "/api/documents/1/hocr",
  "pdf_url": "/api/documents/1/pdf"
}
```

**Verification:**
- ✅ HTTP Status: `200 OK`
- ✅ Response contains document metadata (filename, content_type, etc.)
- ✅ Response contains `pages` array with OCR results
- ✅ Response contains artifact URLs if they were generated

---

## 5. Get hOCR Artifact

**Endpoint:** `GET /api/documents/{document_id}/hocr`

**Command:**
```bash
# Replace {document_id} with the ID from step 3
curl -X GET "http://127.0.0.1:8003/api/documents/1/hocr" \
  -H "x-api-key: dev-local-key" \
  -o "doc_1.hocr"
```

**Expected Response:**
- Content-Type: `application/xhtml+xml`
- Binary/XML content (hOCR format)

**Verification:**
- ✅ HTTP Status: `200 OK`
- ✅ File is saved (check file size > 0)
- ✅ File contains XML/hOCR markup
- ⚠️ If `404 Not Found`, the artifact wasn't generated (set `return_hocr: true` in parse options)

---

## 6. Get PDF Artifact

**Endpoint:** `GET /api/documents/{document_id}/pdf`

**Command:**
```bash
# Replace {document_id} with the ID from step 3
curl -X GET "http://127.0.0.1:8003/api/documents/1/pdf" \
  -H "x-api-key: dev-local-key" \
  -o "doc_1.pdf"
```

**Expected Response:**
- Content-Type: `application/pdf`
- Binary PDF content

**Verification:**
- ✅ HTTP Status: `200 OK`
- ✅ File is saved (check file size > 0)
- ✅ File is a valid PDF (can open in PDF viewer)
- ⚠️ If `404 Not Found`, the artifact wasn't generated (set `return_pdf: true` in parse options)

---

## 7. Search Documents

**Endpoint:** `GET /api/search?q={query}`

**Command:**
```bash
curl -X GET "http://127.0.0.1:8003/api/search?q=test" \
  -H "Content-Type: application/json"
```

**Expected Response:**
```json
{
  "results": [
    {
      "document_id": 1,
      "page_number": 1,
      "snippet": "Found text snippet with <b>test</b> highlighted..."
    }
  ],
  "total": 1
}
```

**Verification:**
- ✅ HTTP Status: `200 OK`
- ✅ Response contains `results` array
- ✅ Response contains `total` count
- ✅ Results contain document_id, page_number, and snippet

**Note:** Query must be at least 2 characters. Returns empty results if no documents match.

---

## 8. Aadhaar Extraction (Optional)

**Endpoint:** `GET /api/documents/{document_id}/aadhaar`

**Command:**
```bash
# Replace {document_id} with the ID from step 3
curl -X GET "http://127.0.0.1:8003/api/documents/1/aadhaar" \
  -H "Content-Type: application/json"
```

**Expected Response:**
```json
{
  "document_id": 1,
  "extract": {
    "masked_aadhaar": "XXXX-XXXX-1234",
    "name": "John Doe",
    "date_of_birth": "01/01/1990",
    "gender": "Male",
    "address": null
  }
}
```

**Verification:**
- ✅ HTTP Status: `200 OK`
- ✅ Response contains Aadhaar-specific extracted fields
- ⚠️ Fields may be `null` if not found in document

---

## Notes

### Endpoints NOT Available:
- ❌ `GET /api/jobs/{id}` - Job status endpoint doesn't exist (jobs are tracked internally)
- ❌ `GET /api/documents` - List all documents endpoint doesn't exist

### Testing Tips:

1. **Create a test image:**
   - Use a simple image with clear text (e.g., screenshot of text document)
   - Save as JPG or PNG

2. **Check API documentation:**
   - Visit `http://127.0.0.1:8003/docs` for interactive Swagger UI
   - Visit `http://127.0.0.1:8003/redoc` for ReDoc documentation

3. **Verify responses:**
   - Use `jq` for pretty JSON: `curl ... | jq '.'`
   - Check HTTP status codes: `curl -w "\nHTTP Status: %{http_code}\n" ...`

4. **Error handling:**
   - `401 Unauthorized`: Check API key in header
   - `404 Not Found`: Document/artifact doesn't exist
   - `400 Bad Request`: Invalid request parameters
   - `500 Internal Server Error`: Check server logs

### Example Test Sequence:

```bash
# 1. Health check
curl http://127.0.0.1:8003/health

# 2. Parse document (save document_id from response)
DOC_ID=$(curl -X POST "http://127.0.0.1:8003/api/parse" \
  -H "x-api-key: dev-local-key" \
  -F "file=@test.jpg" \
  -F "languages=eng" \
  -F 'options={"return_hocr":true,"return_pdf":true}' | jq -r '.document_id')

# 3. Get document
curl "http://127.0.0.1:8003/api/documents/$DOC_ID"

# 4. Get artifacts
curl "http://127.0.0.1:8003/api/documents/$DOC_ID/hocr" -o "doc_$DOC_ID.hocr"
curl "http://127.0.0.1:8003/api/documents/$DOC_ID/pdf" -o "doc_$DOC_ID.pdf"

# 5. Search
curl "http://127.0.0.1:8003/api/search?q=text"
```

