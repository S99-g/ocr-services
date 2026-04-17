# Windows PowerShell script to start the OCR service

# Activate virtual environment if it exists
if (Test-Path "venv\Scripts\Activate.ps1") {
    Write-Host "Activating virtual environment..."
    .\venv\Scripts\Activate.ps1
}

# Check if .env file exists
if (-not (Test-Path ".env")) {
    Write-Host "Warning: .env file not found. Copy .env.example to .env and configure it."
}

# Start the server
Write-Host "Starting OCR service on http://localhost:8003"
Write-Host "API docs available at http://localhost:8003/docs"
python -m uvicorn app.main:app --host 0.0.0.0 --port 8003 --reload

