# Prints debug SHA-1 / SHA-256 for Firebase (Google Sign-In + Android OAuth).
$keytool = "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe"
$keystore = "$env:USERPROFILE\.android\debug.keystore"

if (-not (Test-Path $keytool)) {
    Write-Error "keytool not found at $keytool"
    exit 1
}

& $keytool -list -v -keystore $keystore -alias androiddebugkey -storepass android -keypass android |
    Select-String -Pattern "SHA1:|SHA256:"

Write-Host ""
Write-Host "Add SHA-1 in Firebase Console -> Project settings -> Your apps -> com.banana.project_1"
Write-Host "Then download google-services.json and replace android/app/google-services.json"
