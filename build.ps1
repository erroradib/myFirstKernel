$ErrorActionPreference = 'Stop'

if (-not (Get-Command nasm -ErrorAction SilentlyContinue)) {
    throw 'NASM was not found on PATH. Install NASM, then reopen PowerShell.'
}

$outDir = Join-Path $PSScriptRoot 'build'
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$image = Join-Path $outDir 'calculator.img'

nasm -f bin (Join-Path $PSScriptRoot 'boot.asm') -o $image
if ($LASTEXITCODE -ne 0) { throw "NASM failed with exit code $LASTEXITCODE." }

$bytes = [System.IO.File]::ReadAllBytes($image)
if ($bytes.Length -ne 512) { throw "Boot sector must be 512 bytes; got $($bytes.Length)." }
if ($bytes[510] -ne 0x55 -or $bytes[511] -ne 0xAA) { throw 'Missing BIOS boot signature.' }

Write-Host "Built $image (512-byte BIOS boot sector)."
