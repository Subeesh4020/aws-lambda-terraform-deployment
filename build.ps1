# build.ps1
$ErrorActionPreference = "Stop"

$BuildDir = "$PSScriptRoot\build"
$SrcDir   = "$PSScriptRoot\src"
$ReqFile  = "$PSScriptRoot\requirements.txt"

# 1. Clean any previous build artifacts
if (Test-Path $BuildDir) {
    Remove-Item -Recurse -Force $BuildDir
}
New-Item -ItemType Directory -Path $BuildDir | Out-Null

# 2. Install Linux-compatible dependencies for Python 3.12 (x86_64)
Write-Host "Installing Linux dependencies into build/..." -ForegroundColor Cyan
pip install `
    --platform manylinux2014_x86_64 `
    --target $BuildDir `
    --implementation cp `
    --python-version 3.12 `
    --only-binary=:all: `
    --upgrade `
    -r $ReqFile

# 3. Copy source files directly into the root of build/
Write-Host "Copying src/ contents into build/..." -ForegroundColor Cyan
Copy-Item -Path "$SrcDir\*" -Destination $BuildDir -Recurse -Force

# 4. Clean up __pycache__ and dist-info clutter to keep the zip small
Get-ChildItem -Path $BuildDir -Include "__pycache__", "*.dist-info" -Recurse | Remove-Item -Recurse -Force

Write-Host "Build complete! Ready for Terraform zip." -ForegroundColor Green
