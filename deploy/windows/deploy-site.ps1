param(
  [string]$Source = "$PSScriptRoot\..\..",
  [string]$Destination = "C:\Sites\ppap"
)

$ErrorActionPreference = "Stop"

Write-Host "Deploying site..."
Write-Host "Source: $Source"
Write-Host "Destination: $Destination"

if (-not (Test-Path $Destination)) {
  New-Item -ItemType Directory -Path $Destination -Force | Out-Null
}

$exclude = @(".git", "deploy")
Get-ChildItem -Path $Source -Force | Where-Object {
  $exclude -notcontains $_.Name
} | ForEach-Object {
  $targetPath = Join-Path $Destination $_.Name
  if ($_.PSIsContainer) {
    robocopy $_.FullName $targetPath /E /NFL /NDL /NJH /NJS /NP | Out-Null
  } else {
    Copy-Item $_.FullName -Destination $targetPath -Force
  }
}

Write-Host "Deploy complete."
