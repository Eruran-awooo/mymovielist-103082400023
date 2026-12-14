# Run from PowerShell with Flutter already on PATH.
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw 'Flutter not found. Install Flutter and add flutter/bin to PATH.'
}
if (-not (Test-Path 'android/app/src/main/AndroidManifest.xml')) {
    $temp = Join-Path ([System.IO.Path]::GetTempPath()) ('mymovielist_' + [guid]::NewGuid().ToString('N'))
    try {
        flutter create --no-pub --platforms=android --project-name mymovielist $temp
        if ($LASTEXITCODE -ne 0) { throw 'flutter create failed.' }
        Copy-Item (Join-Path $temp 'android') . -Recurse -Force
        foreach ($file in @('.gitignore', '.metadata')) {
            if (Test-Path (Join-Path $temp $file)) { Copy-Item (Join-Path $temp $file) . -Force }
        }
    } finally {
        if (Test-Path $temp) { Remove-Item $temp -Recurse -Force }
    }
}
$manifest = Join-Path $PWD 'android/app/src/main/AndroidManifest.xml'
$content = [System.IO.File]::ReadAllText($manifest)
if ($content -notmatch 'android.permission.CAMERA') {
    $content = [regex]::Replace($content, '(<manifest\b[^>]*>)', '$1' + "`r`n    " + '<uses-permission android:name="android.permission.CAMERA" />', 1)
}
$content = $content -replace 'android:label="mymovielist"', 'android:label="MyMovieList"'
[System.IO.File]::WriteAllText($manifest, $content, [System.Text.UTF8Encoding]::new($false))
# Retain flutter.minSdkVersion to respect the installed SDK (21 or higher).
flutter pub get
if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed.' }
Write-Host 'Setup complete. Next: dart format lib test; flutter analyze; flutter test; flutter run'
