$ErrorActionPreference = 'Stop'
$qemu = Get-Command qemu-system-i386 -ErrorAction SilentlyContinue
if (-not $qemu) {
    throw 'QEMU was not found on PATH. Install QEMU, then reopen PowerShell.'
}

$image = Join-Path $PSScriptRoot 'build\calculator.img'
if (-not (Test-Path -LiteralPath $image)) {
    & (Join-Path $PSScriptRoot 'build.ps1')
}

& $qemu.Source -drive "format=raw,file=$image" -boot order=c
