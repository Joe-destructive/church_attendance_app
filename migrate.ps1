Write-Host "?? STEP 1: Creating fresh Flutter project..." -ForegroundColor Cyan
$newProject = "church_app_fixed"
flutter create $newProject

Write-Host "`n?? STEP 2: Going to new project..." -ForegroundColor Cyan
cd $newProject

Write-Host "`n?? STEP 3: Removing default Flutter code..." -ForegroundColor Cyan
Remove-Item "lib\main.dart" -Force

Write-Host "`n?? STEP 4: Copying YOUR code..." -ForegroundColor Cyan
Copy-Item "..\church_attendance_app\lib\*" "lib\" -Recurse -Force

Write-Host "`n?? STEP 5: Copying Firebase config if exists..." -ForegroundColor Cyan
if (Test-Path "..\church_attendance_app\android\app\google-services.json") {
    Copy-Item "..\church_attendance_app\android\app\google-services.json" "android\app\" -Force
    Write-Host "? Copied google-services.json" -ForegroundColor Green
}

Write-Host "`n?? STEP 6: Opening pubspec files for you to copy dependencies..." -ForegroundColor Cyan
Write-Host "You need to:" -ForegroundColor Yellow
Write-Host "1. Open OLD pubspec.yaml (left)" -ForegroundColor Yellow
Write-Host "2. Copy ALL dependencies section" -ForegroundColor Yellow
Write-Host "3. Paste into NEW pubspec.yaml (right)" -ForegroundColor Yellow
Write-Host "4. Save and close both" -ForegroundColor Yellow

# Open both files
notepad "..\church_attendance_app\pubspec.yaml"
notepad "pubspec.yaml"

Write-Host "`n? Waiting for you to copy dependencies... Press Enter when done." -ForegroundColor Cyan
pause

Write-Host "`n?? STEP 7: Installing packages..." -ForegroundColor Cyan
flutter pub get

Write-Host "`n?? STEP 8: Testing build..." -ForegroundColor Cyan
flutter build apk --debug

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n? SUCCESS! Project migrated successfully!" -ForegroundColor Green
    Write-Host "Your new project is at: $(Get-Location)" -ForegroundColor Cyan
    Write-Host "Run: flutter run" -ForegroundColor Cyan
} else {
    Write-Host "`n? Build failed. Please check errors above." -ForegroundColor Red
}
