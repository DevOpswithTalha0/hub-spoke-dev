<#
.SYNOPSIS
  Packages the Python Function App into a clean ZIP (no .venv / caches).
#>
[CmdletBinding()]
param(
  [string]$SourceDir = "",
  [string]$OutZip = ""
)

$ErrorActionPreference = "Stop"

$root = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
if (-not $SourceDir) {
  $SourceDir = Join-Path $root "..\backend\function-app"
}
if (-not $OutZip) {
  $OutZip = Join-Path $root "..\backend\function-app\function-app.zip"
}

$SourceDir = (Resolve-Path $SourceDir).Path
$OutZip = [System.IO.Path]::GetFullPath($OutZip)

if (Test-Path $OutZip) {
  Remove-Item $OutZip -Force
}

$stage = Join-Path $env:TEMP ("func-pkg-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $stage | Out-Null

try {
  $include = @(
    "function_app.py",
    "host.json",
    "requirements.txt",
    "__init__.py"
  )

  foreach ($name in $include) {
    $src = Join-Path $SourceDir $name
    if (Test-Path $src) {
      Copy-Item $src -Destination (Join-Path $stage $name)
    }
  }

  $shared = Join-Path $SourceDir "shared"
  if (Test-Path $shared) {
    Copy-Item $shared -Destination (Join-Path $stage "shared") -Recurse
    Get-ChildItem (Join-Path $stage "shared") -Recurse -Directory -Filter "__pycache__" -ErrorAction SilentlyContinue |
      Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
    Get-ChildItem (Join-Path $stage "shared") -Recurse -Include "*.pyc" -ErrorAction SilentlyContinue |
      Remove-Item -Force -ErrorAction SilentlyContinue
  }

  if (-not (Test-Path (Join-Path $stage "function_app.py"))) {
    throw "function_app.py missing - refuse to package"
  }
  if (-not (Test-Path (Join-Path $stage "host.json"))) {
    throw "host.json missing - refuse to package"
  }

  Compress-Archive -Path (Join-Path $stage "*") -DestinationPath $OutZip -Force
  Write-Host "Created package: $OutZip"
  Write-Host "Root entries:"
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  [System.IO.Compression.ZipFile]::OpenRead($OutZip).Entries | ForEach-Object { Write-Host "  $($_.FullName)" }
}
finally {
  Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
}
