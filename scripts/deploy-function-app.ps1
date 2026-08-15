<#
.SYNOPSIS
  Deploys function-app.zip to the Azure Function App.
  Temporarily enables public network access for deployment, then restores private-only.
#>
[CmdletBinding()]
param(
  [string]$ResourceGroup = "",
  [string]$FunctionAppName = "",
  [string]$ZipPath = "",
  [string]$TerraformDir = ""
)

$ErrorActionPreference = "Stop"

$root = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
if (-not $ZipPath) {
  $ZipPath = Join-Path $root "..\backend\function-app\function-app.zip"
}
if (-not $TerraformDir) {
  $TerraformDir = Join-Path $root "..\terraform"
}

function Get-TfOutput([string]$Name) {
  Push-Location $TerraformDir
  try {
    return (terraform output -raw $Name 2>$null)
  } finally {
    Pop-Location
  }
}

if (-not $ResourceGroup) {
  $ResourceGroup = Get-TfOutput "resource_group_name"
}
if (-not $FunctionAppName) {
  $FunctionAppName = Get-TfOutput "function_app_name"
}

if (-not $ResourceGroup -or -not $FunctionAppName) {
  throw "Set -ResourceGroup and -FunctionAppName, or run from a machine with terraform outputs available."
}

if (-not (Test-Path $ZipPath)) {
  Write-Host "Zip not found - packaging first..."
  & (Join-Path $root "package-function-app.ps1")
}

Write-Host "Temporarily enabling public network access for deploy..."
az functionapp update `
  --resource-group $ResourceGroup `
  --name $FunctionAppName `
  --set publicNetworkAccess=Enabled | Out-Null

try {
  Write-Host "Deploying $ZipPath -> $FunctionAppName ..."
  az webapp deploy `
    --resource-group $ResourceGroup `
    --name $FunctionAppName `
    --src-path $ZipPath `
    --type zip `
    --async false
}
finally {
  Write-Host "Restoring publicNetworkAccess=Disabled ..."
  az functionapp update `
    --resource-group $ResourceGroup `
    --name $FunctionAppName `
    --set publicNetworkAccess=Disabled | Out-Null
}

Write-Host "Listing functions:"
az functionapp function list `
  --resource-group $ResourceGroup `
  --name $FunctionAppName `
  --query "[].name" `
  --output tsv
