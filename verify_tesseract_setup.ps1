# PowerShell script to verify Tesseract and Telugu setup

$tesseractPath = "C:\Users\Sarvani.Guttikonda\AppData\Local\Programs\Tesseract-OCR"
$tesseractExe = Join-Path $tesseractPath "tesseract.exe"
$tessdataPath = Join-Path $tesseractPath "tessdata"
$telFile = Join-Path $tessdataPath "tel.traineddata"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Tesseract Setup Verification" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Check Tesseract executable
Write-Host "1. Checking Tesseract executable..." -ForegroundColor Yellow
if (Test-Path $tesseractExe) {
    Write-Host "   ✅ Tesseract found: $tesseractExe" -ForegroundColor Green
    
    # Get version
    try {
        $version = & $tesseractExe --version 2>&1 | Select-Object -First 1
        Write-Host "   Version: $version" -ForegroundColor Gray
    } catch {
        Write-Host "   ⚠️  Could not get version" -ForegroundColor Yellow
    }
} else {
    Write-Host "   ❌ Tesseract NOT found: $tesseractExe" -ForegroundColor Red
    exit 1
}
Write-Host ""

# Check tessdata directory
Write-Host "2. Checking tessdata directory..." -ForegroundColor Yellow
if (Test-Path $tessdataPath) {
    Write-Host "   ✅ Tessdata directory exists: $tessdataPath" -ForegroundColor Green
} else {
    Write-Host "   ❌ Tessdata directory NOT found: $tessdataPath" -ForegroundColor Red
    Write-Host "   Creating directory..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $tessdataPath -Force | Out-Null
    Write-Host "   ✅ Created tessdata directory" -ForegroundColor Green
}
Write-Host ""

# Check Telugu language file
Write-Host "3. Checking Telugu language file..." -ForegroundColor Yellow
if (Test-Path $telFile) {
    $fileSize = (Get-Item $telFile).Length
    $fileSizeMB = [math]::Round($fileSize / 1MB, 2)
    Write-Host "   ✅ Telugu file found: $telFile" -ForegroundColor Green
    Write-Host "   Size: $fileSizeMB MB" -ForegroundColor Gray
} else {
    Write-Host "   ❌ Telugu file NOT found: $telFile" -ForegroundColor Red
    Write-Host "   Run install_telugu_tessdata.ps1 to download it." -ForegroundColor Yellow
}
Write-Host ""

# List all language files
Write-Host "4. Available language files in tessdata:" -ForegroundColor Yellow
$langFiles = Get-ChildItem -Path $tessdataPath -Filter "*.traineddata" -ErrorAction SilentlyContinue
if ($langFiles) {
    $langFiles | ForEach-Object {
        $langName = $_.BaseName
        $size = [math]::Round($_.Length / 1MB, 2)
        Write-Host "   - $langName ($size MB)" -ForegroundColor White
    }
} else {
    Write-Host "   ⚠️  No language files found in tessdata directory" -ForegroundColor Yellow
}
Write-Host ""

# Test Tesseract language list
Write-Host "5. Testing Tesseract language detection..." -ForegroundColor Yellow
try {
    $langsOutput = & $tesseractExe --list-langs 2>&1
    $langsList = $langsOutput | Where-Object { 
        $_ -notmatch "List of available languages" -and 
        $_ -notmatch "^-" -and 
        $_.Trim() -ne "" -and
        $_ -notmatch "Error"
    }
    
    if ($langsList) {
        Write-Host "   Available languages:" -ForegroundColor Cyan
        $langsList | ForEach-Object { Write-Host "     - $_" -ForegroundColor White }
        
        if ($langsList -contains "tel") {
            Write-Host "   ✅ Telugu (tel) is available!" -ForegroundColor Green
        } else {
            Write-Host "   ❌ Telugu (tel) is NOT in the list" -ForegroundColor Red
            Write-Host "   Check if tel.traineddata file exists and is valid." -ForegroundColor Yellow
        }
    } else {
        Write-Host "   ⚠️  Could not parse language list" -ForegroundColor Yellow
        Write-Host "   Output: $langsOutput" -ForegroundColor Gray
    }
} catch {
    Write-Host "   ❌ Error running tesseract --list-langs" -ForegroundColor Red
    Write-Host "   Error: $_" -ForegroundColor Red
}
Write-Host ""

# Check environment variables
Write-Host "6. Checking environment variables..." -ForegroundColor Yellow
$tessdataPrefix = $env:TESSDATA_PREFIX
$tesseractCmd = $env:TESSERACT_CMD

if ($tessdataPrefix) {
    Write-Host "   TESSDATA_PREFIX: $tessdataPrefix" -ForegroundColor Gray
    if (Test-Path $tessdataPrefix) {
        Write-Host "   ✅ TESSDATA_PREFIX path exists" -ForegroundColor Green
    } else {
        Write-Host "   ⚠️  TESSDATA_PREFIX path does not exist" -ForegroundColor Yellow
    }
} else {
    Write-Host "   ⚠️  TESSDATA_PREFIX not set (will be set by application)" -ForegroundColor Yellow
}

if ($tesseractCmd) {
    Write-Host "   TESSERACT_CMD: $tesseractCmd" -ForegroundColor Gray
    if (Test-Path $tesseractCmd) {
        Write-Host "   ✅ TESSERACT_CMD path exists" -ForegroundColor Green
    } else {
        Write-Host "   ⚠️  TESSERACT_CMD path does not exist" -ForegroundColor Yellow
    }
} else {
    Write-Host "   ⚠️  TESSERACT_CMD not set (will be set by application)" -ForegroundColor Yellow
}
Write-Host ""

# Expected paths
Write-Host "7. Expected configuration:" -ForegroundColor Yellow
Write-Host "   Tesseract: $tesseractExe" -ForegroundColor Gray
Write-Host "   Tessdata: $tessdataPath" -ForegroundColor Gray
Write-Host "   Telugu file: $telFile" -ForegroundColor Gray
Write-Host ""

# Summary
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Summary" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

$allGood = $true

if (-not (Test-Path $tesseractExe)) {
    Write-Host "❌ Tesseract executable not found" -ForegroundColor Red
    $allGood = $false
}

if (-not (Test-Path $tessdataPath)) {
    Write-Host "❌ Tessdata directory not found" -ForegroundColor Red
    $allGood = $false
}

if (-not (Test-Path $telFile)) {
    Write-Host "❌ Telugu language file not found" -ForegroundColor Red
    Write-Host "   Run: .\install_telugu_tessdata.ps1" -ForegroundColor Yellow
    $allGood = $false
}

if ($allGood) {
    Write-Host "✅ All checks passed! Tesseract is configured correctly." -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Cyan
    Write-Host "1. Restart your FastAPI server" -ForegroundColor White
    Write-Host "2. Test with: curl -X POST http://127.0.0.1:8003/api/parse ..." -ForegroundColor White
} else {
    Write-Host "⚠️  Some issues found. Please fix them before using the OCR service." -ForegroundColor Yellow
}

Write-Host ""

