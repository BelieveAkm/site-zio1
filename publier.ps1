# Publication du site de la Commune de Zio 1 sur GitHub Pages
# Utilisation :  .\publier.ps1 "message de mise à jour"   (message facultatif)
# Ou double-cliquez sur publier.bat
$ErrorActionPreference = 'Stop'
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}
Set-Location (Split-Path -Parent $MyInvocation.MyCommand.Path)
$message = if ($args.Count -gt 0) { $args -join ' ' } else { 'Mise à jour du site' }

git add -A
git diff --cached --quiet
if ($LASTEXITCODE -eq 0) {
  Write-Host 'Aucune modification : rien à publier.'
  exit 0
}
git commit -m $message
git push origin main
Write-Host ''
Write-Host 'Site publié : https://believeakm.github.io/site-zio1/'
Write-Host '(GitHub met parfois une à deux minutes avant que la page soit à jour.)'
