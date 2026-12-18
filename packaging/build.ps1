# Builds dist\VoiceChanger\VoiceChanger.exe: the live voice changer GUI with torch (CUDA 12.8) bundled.
# Usage:  powershell -ExecutionPolicy Bypass -File packaging\build.ps1 [-Zip]
# -Zip also writes dist\VoiceChanger.zip to hand to friends.
param([switch]$Zip)
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")

uv run --extra chatterbox --extra stream --with "pyinstaller>=6.11" pyinstaller --noconfirm `
    --distpath dist --workpath build packaging\VoiceChanger.spec
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
# build\ only holds PyInstaller's intermediate files, including a VoiceChanger.exe that can't run on its own.
Remove-Item build -Recurse -Force

Copy-Item packaging\README-friends.txt dist\VoiceChanger\README.txt

# Smoke test: load the model, convert a test clip, then report (the EXE has no console; it writes to its log).
$log = Join-Path $env:LOCALAPPDATA "PolyVoiceChanger\voice-changer.log"
$proc = Start-Process dist\VoiceChanger\VoiceChanger.exe -ArgumentList "--check" -Wait -PassThru
Get-Content $log -Tail 5
if ($proc.ExitCode -ne 0) { Write-Error "The --check run failed; see $log" }

if ($Zip) {
    Remove-Item dist\VoiceChanger.zip -ErrorAction SilentlyContinue
    tar.exe -a -c -f dist\VoiceChanger.zip -C dist VoiceChanger
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    Write-Host "Wrote dist\VoiceChanger.zip"
}
