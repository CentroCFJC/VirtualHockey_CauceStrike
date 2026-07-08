param(
    [string]$Target = "10.15.1.146",
    [string]$User = "ucaldas_cauce",
    [string]$LocalPath = (Split-Path -Parent $PSCommandPath)
)

$DocsPath    = "Documentos/caucepingpong"
$DesktopPath = "Escritorio"

$HtmlFile    = Join-Path $LocalPath "caucepingpong.html"
$IconFile    = Join-Path $LocalPath "icon.png"
$DesktopFile = Join-Path $LocalPath "caucepingpong.desktop"

# Validar archivos locales
$missing = @()
if (-not (Test-Path $HtmlFile))    { $missing += "caucepingpong.html" }
if (-not (Test-Path $IconFile))    { $missing += "icon.png" }
if (-not (Test-Path $DesktopFile)) { $missing += "caucepingpong.desktop" }
if ($missing.Count -gt 0) {
    Write-Host "ERROR: Faltan archivos locales: $($missing -join ', ')" -ForegroundColor Red
    exit 1
}

Write-Host "=== Despliegue CAUCE STRIKE ===" -ForegroundColor Cyan
Write-Host "Target:  $User@$Target" -ForegroundColor Gray
Write-Host "Docs:    /home/$User/$DocsPath" -ForegroundColor Gray
Write-Host "Desktop: /home/$User/$DesktopPath/" -ForegroundColor Gray
Write-Host ""

# Crear carpeta temporal con la estructura de despliegue
$deployDir = Join-Path $env:TEMP "caucepingpong-deploy"
Remove-Item -LiteralPath $deployDir -Recurse -Force -ErrorAction SilentlyContinue
$docsDir    = [System.IO.Path]::Combine($deployDir, $DocsPath)
$desktopDir = [System.IO.Path]::Combine($deployDir, $DesktopPath)
New-Item -ItemType Directory -Path $docsDir -Force | Out-Null
New-Item -ItemType Directory -Path $desktopDir -Force | Out-Null
Copy-Item $HtmlFile    -Destination ([System.IO.Path]::Combine($docsDir,    "caucepingpong.html")) -Force
Copy-Item $IconFile    -Destination ([System.IO.Path]::Combine($docsDir,    "icon.png")) -Force
Copy-Item $DesktopFile -Destination ([System.IO.Path]::Combine($desktopDir, "caucepingpong.desktop")) -Force

# Empaquetar en tar.gz
$tarFile = Join-Path $env:TEMP "caucepingpong.tar.gz"
if (Test-Path $tarFile) { Remove-Item $tarFile -Force }

try {
    Push-Location -LiteralPath $deployDir
    & tar -czf $tarFile .
    Pop-Location

    if (-not (Test-Path $tarFile)) {
        throw "No se pudo crear el archivo tar.gz"
    }

    Write-Host "Enviando archivos al target (pide password una sola vez) ..." -ForegroundColor Yellow

    # Enviar tar.gz por stdin y extraerlo en /home/<user>
    $process = Start-Process -FilePath "ssh" -ArgumentList @(
        "$User@$Target",
        "cd /home/$User && mkdir -p $DocsPath $DesktopPath && tar -xzf - && chmod +x $DesktopPath/caucepingpong.desktop"
    ) -RedirectStandardInput $tarFile -NoNewWindow -PassThru -Wait

    if ($process.ExitCode -ne 0) {
        throw "La transferencia fallo con codigo $($process.ExitCode)"
    }

    Write-Host ""
    Write-Host "Despliegue completado exitosamente." -ForegroundColor Green
    Write-Host ""
    Write-Host "Si el icono no aparece en el escritorio, ejecutar en el target:" -ForegroundColor White
    Write-Host "  sudo desktop-file-install ~/Escritorio/caucepingpong.desktop" -ForegroundColor Yellow
}
catch {
    Write-Host ""
    Write-Host "ERROR: $_" -ForegroundColor Red
    Write-Host "Verifica: ssh $User@$Target (acceso, password, firewall)" -ForegroundColor Red
}
finally {
    Remove-Item -LiteralPath $deployDir -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $tarFile -Force -ErrorAction SilentlyContinue
}
