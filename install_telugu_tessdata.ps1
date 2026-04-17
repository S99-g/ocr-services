# PowerShell script to download and install Telugu language dataset for Tesseract OCR
# Tesseract location: C:\Users\Sarvani.Guttikonda\AppData\Local\Programs\Tesseract-OCR

$tesseractPath = "C:\Users\Sarvani.Guttikonda\AppData\Local\Programs\Tesseract-OCR"
$tessdataPath = Join-Path $tesseractPath "tessdata"
$tesseractExe = Join-Path $tesseractPath "tesseract.exe"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Telugu Tesseract Language Data Installer" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Verify Tesseract installation
if (-not (Test-Path $tesseractExe)) {
    Write-Host "❌ Tesseract not found at: $tesseractExe" -ForegroundColor Red
    Write-Host "Please verify your Tesseract installation path." -ForegroundColor Yellow
    exit 1
}

Write-Host "✅ Tesseract found at: $tesseractExe" -ForegroundColor Green

# Create tessdata directory if it doesn't exist
if (-not (Test-Path $tessdataPath)) {
    Write-Host "Creating tessdata directory..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $tessdataPath -Force | Out-Null
    Write-Host "✅ Created tessdata directory: $tessdataPath" -ForegroundColor Green
} else {
    Write-Host "✅ Tessdata directory exists: $tessdataPath" -ForegroundColor Green
}

Write-Host ""

# Download Telugu language data
Write-Host "Downloading Telugu language dataset (tel.traineddata)..." -ForegroundColor Yellow
Write-Host ""

# Option 1: Download from tessdata_best (best quality, recommended)
$tessdataBestUrl = "https://github.com/tesseract-ocr/tessdata_best/raw/main/tel.traineddata"
$outputFile = Join-Path $tessdataPath "tel.traineddata"

# Check if file already exists
if (Test-Path $outputFile) {
    Write-Host "⚠️  tel.traineddata already exists. Do you want to overwrite it?" -ForegroundColor Yellow
    $overwrite = Read-Host "Type 'yes' to overwrite, or press Enter to skip"
    if ($overwrite -ne "yes") {
        Write-Host "Skipping download. Using existing file." -ForegroundColor Gray
    } else {
        Write-Host "Downloading from tessdata_best repository..." -ForegroundColor Yellow
        try {
            Invoke-WebRequest -Uri $tessdataBestUrl -OutFile $outputFile -UseBasicParsing
            Write-Host "✅ Downloaded tel.traineddata successfully!" -ForegroundColor Green
        } catch {
            Write-Host "❌ Failed to download from tessdata_best. Trying alternative source..." -ForegroundColor Red
            
            # Option 2: Try tessdata (standard quality)
            $tessdataUrl = "https://github.com/tesseract-ocr/tessdata/raw/main/tel.traineddata"
            try {
                Invoke-WebRequest -Uri $tessdataUrl -OutFile $outputFile -UseBasicParsing
                Write-Host "✅ Downloaded tel.traineddata from tessdata repository!" -ForegroundColor Green
            } catch {
                Write-Host "❌ Failed to download from both sources." -ForegroundColor Red
                Write-Host "Error: $_" -ForegroundColor Red
                Write-Host ""
                Write-Host "Manual download options:" -ForegroundColor Yellow
                Write-Host "1. Visit: https://github.com/tesseract-ocr/tessdata_best/raw/main/tel.traineddata" -ForegroundColor White
                Write-Host "2. Save the file to: $tessdataPath" -ForegroundColor White
                exit 1
            }
        }
    }
} else {
    Write-Host "Downloading from tessdata_best repository..." -ForegroundColor Yellow
    try {
        Invoke-WebRequest -Uri $tessdataBestUrl -OutFile $outputFile -UseBasicParsing
        Write-Host "✅ Downloaded tel.traineddata successfully!" -ForegroundColor Green
    } catch {
        Write-Host "❌ Failed to download from tessdata_best. Trying alternative source..." -ForegroundColor Red
        
        # Option 2: Try tessdata (standard quality)
        $tessdataUrl = "https://github.com/tesseract-ocr/tessdata/raw/main/tel.traineddata"
        try {
            Invoke-WebRequest -Uri $tessdataUrl -OutFile $outputFile -UseBasicParsing
            Write-Host "✅ Downloaded tel.traineddata from tessdata repository!" -ForegroundColor Green
        } catch {
            Write-Host "❌ Failed to download from both sources." -ForegroundColor Red
            Write-Host "Error: $_" -ForegroundColor Red
            Write-Host ""
            Write-Host "Manual download options:" -ForegroundColor Yellow
            Write-Host "1. Visit: https://github.com/tesseract-ocr/tessdata_best/raw/main/tel.traineddata" -ForegroundColor White
            Write-Host "2. Save the file to: $tessdataPath" -ForegroundColor White
            exit 1
        }
    }
}

# Verify file was downloaded
if (Test-Path $outputFile) {
    $fileSize = (Get-Item $outputFile).Length
    Write-Host ""
    Write-Host "✅ File downloaded successfully!" -ForegroundColor Green
    Write-Host "   Location: $outputFile" -ForegroundColor Gray
    Write-Host "   Size: $([math]::Round($fileSize / 1MB, 2)) MB" -ForegroundColor Gray
} else {
    Write-Host "❌ File not found after download!" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Verify installation by listing languages
Write-Host "Verifying installation..." -ForegroundColor Yellow
Write-Host ""

try {
    $langsOutput = & $tesseractExe --list-langs 2>&1
    $langsList = $langsOutput | Where-Object { $_ -notmatch "List of available languages" -and $_ -notmatch "^-" -and $_.Trim() -ne "" }
    
    Write-Host "Available languages:" -ForegroundColor Cyan
    $langsList | ForEach-Object { Write-Host "  - $_" -ForegroundColor White }
    Write-Host ""
    
    if ($langsList -contains "tel") {
        Write-Host "✅ Telugu (tel) language is installed and ready!" -ForegroundColor Green
    } else {
        Write-Host "⚠️  Telugu (tel) not found in language list." -ForegroundColor Yellow
        Write-Host "   The file may need to be in a different location or Tesseract needs restart." -ForegroundColor Yellow
    }
} catch {
    Write-Host "❌ Error running tesseract --list-langs" -ForegroundColor Red
    Write-Host "Error: $_" -ForegroundColor Red
}

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Installation Complete!" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Test Telugu OCR with:" -ForegroundColor Yellow
Write-Host "  tesseract test_telugu.png output -l tel" -ForegroundColor White
Write-Host ""
Write-Host "Or use in your OCR service:" -ForegroundColor Yellow
Write-Host "  languages=tel" -ForegroundColor White
Write-Host "  languages=eng+tel  (for English + Telugu)" -ForegroundColor White

