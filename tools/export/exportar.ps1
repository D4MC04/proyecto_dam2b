# Exporta el juego a AstroArtillery.exe (portable, datos dentro) en la raíz del proyecto.
# Uso (desde cualquier carpeta): powershell -NoProfile -ExecutionPolicy Bypass -File tools/export/exportar.ps1
$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "..\..")).Path

if (-not $env:GODOT -or -not (Test-Path $env:GODOT)) {
	Write-Host "Falta la variable GODOT (ruta a Godot.exe). Ponla en .claude/settings.local.json, ver docs/CLAUDE-CODE.md."
	exit 1
}

# Plantillas de exportación (se instalan una vez, una carpeta por versión de Godot).
$templatesDir = Join-Path $env:APPDATA "Godot\export_templates"
$found = $null
if (Test-Path $templatesDir) {
	$found = Get-ChildItem $templatesDir -Directory | Where-Object { Test-Path (Join-Path $_.FullName "windows_release_x86_64.exe") } | Select-Object -First 1
}
if (-not $found) {
	Write-Host "Faltan las plantillas de exportación de Godot."
	Write-Host "Instálalas una vez: abre Godot > Proyecto > Exportar > 'Administrar plantillas de exportación' > Descargar e instalar."
	exit 1
}

$out = Join-Path $root "AstroArtillery.exe"
if (Test-Path $out) { Remove-Item $out -Force }
& $env:GODOT --headless --path $root --export-release "Windows Portable" $out
if ($LASTEXITCODE -ne 0 -or -not (Test-Path $out)) {
	Write-Host "La exportación ha fallado."
	exit 1
}
$mb = [math]::Round((Get-Item $out).Length / 1MB, 1)
Write-Host "Listo: $out ($mb MB). Pásalo tal cual: no necesita nada más."
