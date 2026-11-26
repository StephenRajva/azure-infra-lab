# PowerShell equivalent of scripts/deploy.sh using the Az module.
# Prerequisites: Install-Module Az -Scope CurrentUser ; Connect-AzAccount ; Bicep CLI on PATH
# Set the same environment variables as deploy.sh first, for example:
#   $env:AZLAB_ALERT_EMAIL = "you@example.com"
#   $env:AZLAB_SSH_PUBLIC_KEY = Get-Content "$HOME/.ssh/id_ed25519.pub"
#   $env:AZLAB_ADMIN_IP = "$((Invoke-RestMethod https://api.ipify.org))/32"

$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')

foreach ($name in 'AZLAB_ALERT_EMAIL', 'AZLAB_SSH_PUBLIC_KEY', 'AZLAB_ADMIN_IP') {
    if (-not [Environment]::GetEnvironmentVariable($name)) { throw "Set environment variable $name" }
}
if (-not $env:AZLAB_LOCATION) { $env:AZLAB_LOCATION = 'centralindia' }

Get-AzContext | Select-Object Name, Account

$deploymentName = "azlab-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
$result = New-AzSubscriptionDeployment `
    -Name $deploymentName `
    -Location $env:AZLAB_LOCATION `
    -TemplateFile 'infra/main.bicep' `
    -TemplateParameterFile 'infra/main.bicepparam'

$result.Outputs | ConvertTo-Json -Depth 5 | Tee-Object -FilePath 'deployment-outputs.json'
