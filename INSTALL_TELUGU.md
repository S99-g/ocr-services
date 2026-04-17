# Installing Telugu Language Support for Tesseract OCR

This guide helps you download and install the Telugu language dataset (`tel.traineddata`) for Tesseract OCR.

## Quick Installation

### Option 1: Automated Script (Recommended)

Run the PowerShell script:

```powershell
.\install_telugu_tessdata.ps1
```

This script will:
- ✅ Verify your Tesseract installation
- ✅ Download `tel.traineddata` from the official repository
- ✅ Save it to the correct tessdata folder
- ✅ Verify the installation

### Option 2: Manual Installation

1. **Download the file:**
   - Visit: https://github.com/tesseract-ocr/tessdata_best/raw/main/tel.traineddata
   - Or: https://github.com/tesseract-ocr/tessdata/raw/main/tel.traineddata
   - Right-click and "Save As" the file

2. **Save to tessdata folder:**
   ```
   C:\Users\Sarvani.Guttikonda\AppData\Local\Programs\Tesseract-OCR\tessdata\tel.traineddata
   ```

3. **Verify installation:**
   ```powershell
   C:\Users\Sarvani.Guttikonda\AppData\Local\Programs\Tesseract-OCR\tesseract.exe --list-langs
   ```
   
   You should see `tel` in the list.

## Verification

### Check Available Languages

```powershell
C:\Users\Sarvani.Guttikonda\AppData\Local\Programs\Tesseract-OCR\tesseract.exe --list-langs
```

**Expected output:**
```
List of available languages (2):
eng
tel
```

### Test Telugu OCR

1. **Command line test:**
   ```powershell
   tesseract test_telugu.png output -l tel
   ```
   
   This creates `output.txt` with the extracted text.

2. **Test with your OCR API:**
   ```powershell
   curl -X POST "http://127.0.0.1:8003/api/parse" `
     -H "x-api-key: dev-local-key" `
     -F "file=@test_telugu.png" `
     -F "languages=tel" `
     -F 'options={"detect_orientation":true,"deskew":true}'
   ```

3. **Multilingual (English + Telugu):**
   ```powershell
   curl -X POST "http://127.0.0.1:8003/api/parse" `
     -H "x-api-key: dev-local-key" `
     -F "file=@test_image.png" `
     -F "languages=eng+tel" `
     -F 'options={}'
   ```

## Troubleshooting

### Issue: "tel.traineddata not found"

**Solution:**
1. Verify the file exists:
   ```powershell
   Test-Path "C:\Users\Sarvani.Guttikonda\AppData\Local\Programs\Tesseract-OCR\tessdata\tel.traineddata"
   ```
   Should return `True`

2. Check file size (should be ~2-5 MB):
   ```powershell
   (Get-Item "C:\Users\Sarvani.Guttikonda\AppData\Local\Programs\Tesseract-OCR\tessdata\tel.traineddata").Length
   ```

3. Restart your FastAPI server after installation

### Issue: "tel" not in language list

**Solution:**
1. Make sure the file is named exactly `tel.traineddata` (not `tel.traineddata.txt`)
2. Check Tesseract version:
   ```powershell
   tesseract --version
   ```
   Should be 5.x for best compatibility

3. Try downloading from the alternative source:
   - https://github.com/tesseract-ocr/tessdata/raw/main/tel.traineddata

### Issue: Download fails

**Solution:**
1. Check internet connection
2. Try downloading manually from:
   - https://github.com/tesseract-ocr/tessdata_best/releases
   - https://github.com/tesseract-ocr/tessdata/releases
3. Use a browser to download and save manually

## Language Codes

Common language codes for Tesseract:
- `eng` - English
- `tel` - Telugu
- `hin` - Hindi
- `tam` - Tamil
- `kan` - Kannada
- `mal` - Malayalam
- `guj` - Gujarati
- `pan` - Punjabi
- `ben` - Bengali
- `ori` - Odia
- `mar` - Marathi

## Using Multiple Languages

You can combine multiple languages:

```powershell
# English + Telugu
languages=eng+tel

# English + Hindi + Telugu
languages=eng+hin+tel
```

## Additional Resources

- **Tesseract Documentation:** https://tesseract-ocr.github.io/
- **Language Data Repository:** https://github.com/tesseract-ocr/tessdata_best
- **Standard Models:** https://github.com/tesseract-ocr/tessdata
- **Fast Models:** https://github.com/tesseract-ocr/tessdata_fast

## Test Script

Run the test script to verify everything works:

```powershell
.\test_telugu_ocr.ps1
```

This will:
- ✅ Check if Telugu is installed
- ✅ Show available languages
- ✅ Provide test commands
- ✅ Optionally run an interactive test

