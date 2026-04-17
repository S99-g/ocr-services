# OCR Service API Test Script for Windows PowerShell
# Make sure your server is running at http://127.0.0.1:8003

$BaseUrl = "http://127.0.0.1:8003"
$ApiKey = "dev-local-key"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "OCR Service API Test Suite" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# 1. Health Check
Write-Host "1. Testing Health Check (GET /health)..." -ForegroundColor Yellow
Write-Host "----------------------------------------"
try {
    $response = Invoke-RestMethod -Uri "$BaseUrl/health" -Method Get -ContentType "application/json"
    Write-Host ($response | ConvertTo-Json -Depth 10) -ForegroundColor Green
    Write-Host "✅ Expected: {`"status`": `"healthy`"}" -ForegroundColor Green
} catch {
    Write-Host "❌ Error: $_" -ForegroundColor Red
}
Write-Host ""

# 2. Root Endpoint
Write-Host "2. Testing Root Endpoint (GET /)..." -ForegroundColor Yellow
Write-Host "----------------------------------------"
try {
    $response = Invoke-RestMethod -Uri "$BaseUrl/" -Method Get -ContentType "application/json"
    Write-Host ($response | ConvertTo-Json -Depth 10) -ForegroundColor Green
} catch {
    Write-Host "❌ Error: $_" -ForegroundColor Red
}
Write-Host ""

# 3. Upload and Parse Document
Write-Host "3. Testing OCR Parse (POST /api/parse)..." -ForegroundColor Yellow
Write-Host "----------------------------------------"
Write-Host "Note: You need to provide a path to an image file" -ForegroundColor Gray
$imagePath = Read-Host "Enter path to image file (or press Enter to skip)"

if ($imagePath -and (Test-Path $imagePath)) {
    try {
        $file = Get-Item $imagePath
        $options = '{"detect_orientation":true,"deskew":true,"tables":"auto","kv":true,"return_hocr":true,"return_pdf":true,"dpi":300,"psm":6}'
        
        $headers = @{
            "x-api-key" = $ApiKey
        }
        
        $formData = @{
            file = $file
            languages = "eng"
            options = $options
        }
        
        $response = Invoke-RestMethod -Uri "$BaseUrl/api/parse" -Method Post -Headers $headers -Form $formData
        Write-Host ($response | ConvertTo-Json -Depth 10) -ForegroundColor Green
        
        $documentId = $response.document_id
        Write-Host "✅ Document ID extracted: $documentId" -ForegroundColor Green
    } catch {
        Write-Host "❌ Error: $_" -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor Red
        $documentId = Read-Host "Enter document_id manually (or press Enter to skip remaining tests)"
    }
} else {
    Write-Host "⚠️  Skipping parse test - no valid image file provided" -ForegroundColor Yellow
    $documentId = Read-Host "Enter document_id to test other endpoints (or press Enter to skip)"
}
Write-Host ""

if ($documentId) {
    # 4. Get Document Details
    Write-Host "4. Testing Get Document (GET /api/documents/$documentId)..." -ForegroundColor Yellow
    Write-Host "----------------------------------------"
    try {
        $response = Invoke-RestMethod -Uri "$BaseUrl/api/documents/$documentId" -Method Get -ContentType "application/json"
        Write-Host ($response | ConvertTo-Json -Depth 10) -ForegroundColor Green
        Write-Host "✅ Expected: JSON with document metadata, pages, text, layout" -ForegroundColor Green
    } catch {
        Write-Host "❌ Error: $_" -ForegroundColor Red
    }
    Write-Host ""
    
    # 5. Get hOCR Artifact
    Write-Host "5. Testing Get hOCR (GET /api/documents/$documentId/hocr)..." -ForegroundColor Yellow
    Write-Host "----------------------------------------"
    try {
        $headers = @{
            "x-api-key" = $ApiKey
        }
        $response = Invoke-WebRequest -Uri "$BaseUrl/api/documents/$documentId/hocr" -Method Get -Headers $headers -OutFile "doc_$documentId.hocr"
        $fileInfo = Get-Item "doc_$documentId.hocr"
        Write-Host "✅ hOCR file saved as: doc_$documentId.hocr" -ForegroundColor Green
        Write-Host "   File size: $($fileInfo.Length) bytes" -ForegroundColor Green
    } catch {
        if ($_.Exception.Response.StatusCode -eq 404) {
            Write-Host "⚠️  hOCR artifact not found (may not have been generated)" -ForegroundColor Yellow
        } else {
            Write-Host "❌ Error: $_" -ForegroundColor Red
        }
    }
    Write-Host ""
    
    # 6. Get PDF Artifact
    Write-Host "6. Testing Get PDF (GET /api/documents/$documentId/pdf)..." -ForegroundColor Yellow
    Write-Host "----------------------------------------"
    try {
        $headers = @{
            "x-api-key" = $ApiKey
        }
        $response = Invoke-WebRequest -Uri "$BaseUrl/api/documents/$documentId/pdf" -Method Get -Headers $headers -OutFile "doc_$documentId.pdf"
        $fileInfo = Get-Item "doc_$documentId.pdf"
        Write-Host "✅ PDF file saved as: doc_$documentId.pdf" -ForegroundColor Green
        Write-Host "   File size: $($fileInfo.Length) bytes" -ForegroundColor Green
    } catch {
        if ($_.Exception.Response.StatusCode -eq 404) {
            Write-Host "⚠️  PDF artifact not found (may not have been generated)" -ForegroundColor Yellow
        } else {
            Write-Host "❌ Error: $_" -ForegroundColor Red
        }
    }
    Write-Host ""
    
    # 7. Test Search
    Write-Host "7. Testing Search (GET /api/search?q=test)..." -ForegroundColor Yellow
    Write-Host "----------------------------------------"
    try {
        $response = Invoke-RestMethod -Uri "$BaseUrl/api/search?q=test" -Method Get -ContentType "application/json"
        Write-Host ($response | ConvertTo-Json -Depth 10) -ForegroundColor Green
        Write-Host "✅ Expected: JSON with search results array" -ForegroundColor Green
    } catch {
        Write-Host "❌ Error: $_" -ForegroundColor Red
    }
    Write-Host ""
    
    # 8. Test Aadhaar Extraction
    Write-Host "8. Testing Aadhaar Extraction (GET /api/documents/$documentId/aadhaar)..." -ForegroundColor Yellow
    Write-Host "----------------------------------------"
    try {
        $response = Invoke-RestMethod -Uri "$BaseUrl/api/documents/$documentId/aadhaar" -Method Get -ContentType "application/json"
        Write-Host ($response | ConvertTo-Json -Depth 10) -ForegroundColor Green
        Write-Host "✅ Expected: JSON with Aadhaar-specific extracted fields" -ForegroundColor Green
    } catch {
        Write-Host "❌ Error: $_" -ForegroundColor Red
    }
    Write-Host ""
}

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Test Suite Complete!" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

