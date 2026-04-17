# PowerShell script to test Telugu OCR
# This script helps you test Telugu OCR functionality

$tesseractExe = "C:\Users\Sarvani.Guttikonda\AppData\Local\Programs\Tesseract-OCR\tesseract.exe"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Telugu OCR Test" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Check if Tesseract is available
if (-not (Test-Path $tesseractExe)) {
    Write-Host "❌ Tesseract not found at: $tesseractExe" -ForegroundColor Red
    exit 1
}

# List available languages
Write-Host "Checking available languages..." -ForegroundColor Yellow
$langsOutput = & $tesseractExe --list-langs 2>&1
$langsList = $langsOutput | Where-Object { $_ -notmatch "List of available languages" -and $_ -notmatch "^-" -and $_.Trim() -ne "" }

if ($langsList -contains "tel") {
    Write-Host "✅ Telugu (tel) is available!" -ForegroundColor Green
} else {
    Write-Host "❌ Telugu (tel) is NOT available!" -ForegroundColor Red
    Write-Host "Please run install_telugu_tessdata.ps1 first." -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "Available languages:" -ForegroundColor Cyan
$langsList | ForEach-Object { Write-Host "  - $_" -ForegroundColor White }
Write-Host ""

# Test command
Write-Host "To test Telugu OCR, use one of these commands:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Basic test (replace 'test_telugu.png' with your image):" -ForegroundColor Cyan
Write-Host "   tesseract test_telugu.png output -l tel" -ForegroundColor White
Write-Host ""

Write-Host "2. With confidence scores:" -ForegroundColor Cyan
Write-Host "   tesseract test_telugu.png output -l tel --psm 6" -ForegroundColor White
Write-Host ""

Write-Host "3. English + Telugu (multilingual):" -ForegroundColor Cyan
Write-Host "   tesseract test_telugu.png output -l eng+tel" -ForegroundColor White
Write-Host ""

Write-Host "4. Test via your OCR API:" -ForegroundColor Cyan
Write-Host "   curl -X POST http://127.0.0.1:8003/api/parse \" -ForegroundColor White
Write-Host "     -H \"x-api-key: dev-local-key\" \" -ForegroundColor White
Write-Host "     -F \"file=@test_telugu.png\" \" -ForegroundColor White
Write-Host "     -F \"languages=tel\" \" -ForegroundColor White
Write-Host "     -F 'options={\"detect_orientation\":true,\"deskew\":true}'" -ForegroundColor White
Write-Host ""

# Interactive test
$testImage = Read-Host "Enter path to Telugu image file (or press Enter to skip)"
if ($testImage -and (Test-Path $testImage)) {
    Write-Host ""
    Write-Host "Running OCR test..." -ForegroundColor Yellow
    
    $outputFile = "telugu_test_output"
    try {
        & $tesseractExe $testImage $outputFile -l tel --psm 6
        
        if (Test-Path "$outputFile.txt") {
            Write-Host ""
            Write-Host "✅ OCR completed successfully!" -ForegroundColor Green
            Write-Host ""
            Write-Host "Output saved to: $outputFile.txt" -ForegroundColor Cyan
            Write-Host ""
            Write-Host "First 500 characters of output:" -ForegroundColor Yellow
            Write-Host "----------------------------------------" -ForegroundColor Gray
            Get-Content "$outputFile.txt" -TotalCount 20 | ForEach-Object { Write-Host $_ -ForegroundColor White }
            Write-Host "----------------------------------------" -ForegroundColor Gray
        } else {
            Write-Host "⚠️  Output file not created. Check for errors above." -ForegroundColor Yellow
        }
    } catch {
        Write-Host "❌ Error running OCR: $_" -ForegroundColor Red
    }
} else {
    Write-Host "Skipping interactive test." -ForegroundColor Gray
}

Write-Host ""
Write-Host "==========================================" -ForegroundColor Cyan

