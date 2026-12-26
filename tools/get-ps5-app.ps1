#requires -Version 5.1
<#
.SYNOPSIS
Builds the Tekken Tag Tournament 2 PS5 app folder for firmware 14.00 to 14.42.

.DESCRIPTION
Downloads the official release 01.000.059 ZIP, checks its SHA-256, extracts it,
replaces the two helper programs with the rebuilt 14.x versions from this
repository,
and checks their SHA-256 values and the app folder layout.

The fixed helper programs are in the payloads folder next to this tools folder.
Run this script from a clone or extracted copy of this repository.

.EXAMPLE
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\get-ps5-app.ps1

.EXAMPLE
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\get-ps5-app.ps1 -OutDir D:\TTT2-PS5
#>
[CmdletBinding()]
param(
    [string]$OutDir = (Join-Path $env:USERPROFILE 'Downloads\TTT2-PS5'),
    [string]$ZipPath = ''
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$url = 'https://github.com/PrimetimeFluff/tekken-tag-tournament2-ps5/releases/download/01.000.059/PPSA99536.zip'
$officialZipHash = '95962deb9a6833747d0fb5dd7b5faeab89de21405e1a663cf11f3943ed4cffd8'
$fixedPayloads = @{
    'payloads\tekken-installer.elf'    = '386cc093a3f519acdad0cf10c5f78e748455b2c26d7cce6ec7fa45e75764a40d'
    'payloads\tekken-cache-writer.elf' = 'c99c070190f1e8754e4bcc58105b50720efb50ed427b151d5e6b3bbd434d7302'
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

if (-not $ZipPath) {
    $ZipPath = Join-Path $OutDir 'PPSA99536.zip'
    if (-not (Test-Path -LiteralPath $ZipPath -PathType Leaf)) {
        Write-Host 'Downloading the official PPSA99536.zip (57 MB) from GitHub...'
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        Invoke-WebRequest -Uri $url -OutFile $ZipPath -UseBasicParsing
    }
}

if (-not (Test-Path -LiteralPath $ZipPath -PathType Leaf)) {
    throw "ZIP file not found: $ZipPath"
}

Write-Host 'Checking the SHA-256 of the official ZIP file...'
$hash = (Get-FileHash -LiteralPath $ZipPath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($hash -ne $officialZipHash) {
    throw (("SHA-256 mismatch for {0}.`n  got:      {1}`n  expected: {2}`n" -f $ZipPath, $hash, $officialZipHash) +
          'Do not install this file. Download it again from the official release page.')
}
Write-Host 'Official ZIP SHA-256 OK.'

$extractDir = Join-Path $OutDir 'extracted'
if (Test-Path -LiteralPath $extractDir) {
    Remove-Item -LiteralPath $extractDir -Recurse -Force
}
Write-Host 'Extracting...'
Expand-Archive -LiteralPath $ZipPath -DestinationPath $extractDir

$appDir = Join-Path $extractDir 'PPSA99536'
$needed = @(
    'eboot.bin',
    'payloads\tekken-installer.elf',
    'payloads\tekken-cache-writer.elf',
    'sce_module\libc.prx',
    'sce_sys\param.json',
    'sce_sys\icon0.png'
)
foreach ($rel in $needed) {
    $file = Join-Path $appDir $rel
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
        throw "A file is missing after extracting: $file"
    }
}

$param = Get-Content -LiteralPath (Join-Path $appDir 'sce_sys\param.json') -Raw | ConvertFrom-Json
if ($param.titleId -ne 'PPSA99536') {
    throw "Unexpected title ID in param.json: $($param.titleId)"
}
if ($param.contentVersion -ne '01.000.058') {
    throw "Unexpected content version in param.json: $($param.contentVersion)"
}

$payloadDir = Join-Path $PSScriptRoot '..\payloads'
foreach ($rel in ($fixedPayloads.Keys | Sort-Object)) {
    $name = Split-Path -Leaf $rel
    $source = Join-Path $payloadDir $name
    $target = Join-Path $appDir $rel
    if (-not (Test-Path -LiteralPath $source -PathType Leaf)) {
        throw "Fixed helper program not found: $source`nKeep the tools and payloads folders together."
    }
    $sourceHash = (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($sourceHash -ne $fixedPayloads[$rel]) {
        throw "SHA-256 mismatch for the fixed helper program: $source`n  got:      $sourceHash`n  expected: $($fixedPayloads[$rel])"
    }
    Copy-Item -LiteralPath $source -Destination $target -Force
    $targetHash = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($targetHash -ne $fixedPayloads[$rel]) {
        throw "The fixed helper program was not copied correctly: $target"
    }
    Write-Host "Applied 14.x fix: $rel ($targetHash)"
}

Write-Host ''
Write-Host "App folder ready: $appDir"
Write-Host 'Copy the folder PPSA99536 to /data/homebrew/ on the PS5. Use the folder method only, not a PKG.'
Write-Host 'See docs/FIRMWARE-14.X-FIX.md for checksums and install steps.'
