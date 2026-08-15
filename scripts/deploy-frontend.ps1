<#
.SYNOPSIS
  Builds Next.js standalone output and deploys to Azure Web App.
#>
[CmdletBinding()]
param(
  [string]$ResourceGroup = "",
  [string]$WebAppName = "",
  [string]$FrontendDir = "",
  [string]$TerraformDir = "",
  [string]$BackendApiBaseUrl = ""
)

$ErrorActionPreference = "Stop"

$root = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
if (-not $FrontendDir) {
  $FrontendDir = Join-Path $root "..\frontend"
}
if (-not $TerraformDir) {
  $TerraformDir = Join-Path $root "..\terraform"
}

$FrontendDir = (Resolve-Path $FrontendDir).Path

function Get-TfOutput([string]$Name) {
  Push-Location $TerraformDir
  try {
    return (terraform output -raw $Name 2>$null)
  } finally {
    Pop-Location
  }
}

if (-not $ResourceGroup) { $ResourceGroup = Get-TfOutput "resource_group_name" }
if (-not $WebAppName) { $WebAppName = Get-TfOutput "frontend_webapp_name" }
if (-not $BackendApiBaseUrl) {
  $hostName = Get-TfOutput "function_default_hostname"
  if ($hostName) { $BackendApiBaseUrl = "https://$hostName/api" }
}

if (-not $ResourceGroup -or -not $WebAppName) {
  throw "Set -ResourceGroup and -WebAppName, or ensure terraform outputs exist."
}

Push-Location $FrontendDir
try {
  if (-not (Test-Path "node_modules")) {
    npm ci
  }

  if ($BackendApiBaseUrl) {
    "BACKEND_API_BASE_URL=$BackendApiBaseUrl" | Set-Content -Path ".env.production" -Encoding utf8
  }

  npm run build

  $standalone = Join-Path $FrontendDir ".next\standalone"
  if (-not (Test-Path $standalone)) {
    throw "Standalone output missing. Ensure next.config has output: 'standalone'."
  }

  $staticSrc = Join-Path $FrontendDir ".next\static"
  $staticDst = Join-Path $standalone ".next\static"
  New-Item -ItemType Directory -Force -Path $staticDst | Out-Null
  Copy-Item $staticSrc\* $staticDst -Recurse -Force

  $publicSrc = Join-Path $FrontendDir "public"
  if (Test-Path $publicSrc) {
    Copy-Item $publicSrc (Join-Path $standalone "public") -Recurse -Force
  }

  $zip = Join-Path $env:TEMP "hubspoke-frontend.zip"
  if (Test-Path $zip) { Remove-Item $zip -Force }

  Push-Location $standalone
  try {
    Compress-Archive -Path * -DestinationPath $zip -Force
  } finally {
    Pop-Location
  }

  if ($BackendApiBaseUrl) {
    az webapp config appsettings set `
      --resource-group $ResourceGroup `
      --name $WebAppName `
      --settings BACKEND_API_BASE_URL=$BackendApiBaseUrl PORT=8080 WEBSITES_PORT=8080 HOSTNAME=0.0.0.0 | Out-Null
  }

  Write-Host "Deploying frontend zip to $WebAppName ..."
  az webapp deploy `
    --resource-group $ResourceGroup `
    --name $WebAppName `
    --src-path $zip `
    --type zip `
    --async false

  $url = Get-TfOutput "frontend_url"
  if ($url) { Write-Host "Frontend URL: $url" }
}
finally {
  Pop-Location
}
