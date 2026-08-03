param(
    [string]$Target,
    [string]$User,
    [string]$ConfigPath = (Join-Path (Split-Path -Parent $PSCommandPath) "config.json")
)

$LocalPath = Split-Path -Parent $PSCommandPath

# --- Cargar configuracion ---
$cfg = $null
if (Test-Path $ConfigPath) {
    try {
        $cfg = Get-Content $ConfigPath -Raw | ConvertFrom-Json
        Write-Host "Configuracion cargada desde: $ConfigPath" -ForegroundColor Gray
    } catch {
        Write-Host "ADVERTENCIA: Error al leer config.json, usando valores por defecto" -ForegroundColor Yellow
    }
}

# Parametros: cmdline > config.json > defaults
$cfgHost = if ($Target)     { $Target }
          elseif ($cfg.remote.host) { $cfg.remote.host }
          else              { "10.15.1.146" }

$cfgUser = if ($User)       { $User }
          elseif ($cfg.remote.user) { $cfg.remote.user }
          else              { "ucaldas_cauce" }

$docsPath    = if ($cfg.remote.docsPath)    { $cfg.remote.docsPath }    else { "Documentos/caucepingpong" }
$desktopPath = if ($cfg.remote.desktopPath) { $cfg.remote.desktopPath } else { "Escritorio" }

$htmlFile    = if ($cfg.game.htmlFile)    { $cfg.game.htmlFile }    else { "caucepingpong.html" }
$iconFile    = if ($cfg.game.iconFile)    { $cfg.game.iconFile }    else { "assets/icon.png" }
$assetsDir   = if ($cfg.game.assetsDir)   { $cfg.game.assetsDir }   else { "assets" }
$gameTitle   = if ($cfg.game.title)       { $cfg.game.title }       else { "CAUCE STRIKE" }

# --- Validar archivos locales ---
$HtmlPath     = Join-Path $LocalPath $htmlFile
$IconPath     = Join-Path $LocalPath $iconFile
$LocalAssets  = Join-Path $LocalPath $assetsDir

$missing = @()
if (-not (Test-Path $HtmlPath)) { $missing += $htmlFile }
if (-not (Test-Path $IconPath)) { $missing += $iconFile }
if (-not (Test-Path $LocalAssets)) { $missing += $assetsDir }
if ($missing.Count -gt 0) {
    Write-Host "ERROR: Faltan archivos locales: $($missing -join ', ')" -ForegroundColor Red
    exit 1
}

Write-Host "=== Despliegue $gameTitle ===" -ForegroundColor Cyan
Write-Host "Target:  $cfgUser@$cfgHost" -ForegroundColor Gray
Write-Host "Docs:    /home/$cfgUser/$docsPath" -ForegroundColor Gray
Write-Host "Desktop: /home/$cfgUser/$desktopPath/" -ForegroundColor Gray
Write-Host ""

# --- Generar .desktop con rutas reales ---
$desktopContent = @"
[Desktop Entry]
Type=Application
Name=$gameTitle
Comment=Juego de ping-pong multijugador para pantalla tactil
Exec=google-chrome --kiosk --start-fullscreen --no-first-run --disable-session-crashed-bubble --disable-restore-session-state --password-store=basic /home/$cfgUser/$docsPath/$htmlFile
Icon=/home/$cfgUser/$docsPath/$iconFile
Terminal=false
Categories=Game;
StartupNotify=false
"@

# --- Crear carpeta temporal y estructurar despliegue ---
$deployDir = Join-Path $env:TEMP "caucepingpong-deploy"
Remove-Item -LiteralPath $deployDir -Recurse -Force -ErrorAction SilentlyContinue
$docsDir    = [System.IO.Path]::Combine($deployDir, $docsPath)
$desktopDir = [System.IO.Path]::Combine($deployDir, $desktopPath)
New-Item -ItemType Directory -Path $docsDir -Force   | Out-Null
New-Item -ItemType Directory -Path $desktopDir -Force | Out-Null

Copy-Item $HtmlPath -Destination ([System.IO.Path]::Combine($docsDir, $htmlFile)) -Force
Copy-Item -LiteralPath $LocalAssets -Destination $docsDir -Recurse -Force

# Icono (si vive dentro de assets ya quedó copiado; si no, se copia aparte)
$iconInAssets = $iconFile.StartsWith("$assetsDir/")
if (-not $iconInAssets) {
    $iconDest = [System.IO.Path]::Combine($docsDir, $iconFile)
    $iconDestDir = Split-Path -Parent $iconDest
    if (-not (Test-Path $iconDestDir)) { New-Item -ItemType Directory -Path $iconDestDir -Force | Out-Null }
    Copy-Item $IconPath -Destination $iconDest -Force
}

# Escribir .desktop generado
$desktopOut = [System.IO.Path]::Combine($desktopDir, "caucepingpong.desktop")
Set-Content -LiteralPath $desktopOut -Value $desktopContent -NoNewline

# --- Empaquetar y enviar ---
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

    $process = Start-Process -FilePath "ssh" -ArgumentList @(
        "$cfgUser@$cfgHost",
        "cd /home/$cfgUser && mkdir -p $docsPath $desktopPath && tar -xzf - && chmod +x $desktopPath/caucepingpong.desktop"
    ) -RedirectStandardInput $tarFile -NoNewWindow -PassThru -Wait

    if ($process.ExitCode -ne 0) {
        throw "La transferencia fallo con codigo $($process.ExitCode)"
    }

    Write-Host ""
    Write-Host "Despliegue completado exitosamente." -ForegroundColor Green
    Write-Host ""
    Write-Host "Si el icono no aparece en el escritorio, ejecutar en el target:" -ForegroundColor White
    Write-Host "  sudo desktop-file-install ~/$desktopPath/caucepingpong.desktop" -ForegroundColor Yellow
} catch {
    Write-Host ""
    Write-Host "ERROR: $_" -ForegroundColor Red
    Write-Host "Verifica: ssh $cfgUser@$cfgHost (acceso, password, firewall)" -ForegroundColor Red
} finally {
    Remove-Item -LiteralPath $deployDir -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $tarFile -Force -ErrorAction SilentlyContinue
}
