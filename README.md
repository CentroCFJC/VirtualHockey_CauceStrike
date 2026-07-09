# CAUCE STRIKE

Juego de ping-pong multijugador local para pantalla táctil, diseñado para ejecutarse en **Elo Touch Solutions ECMG2 Refresh** (1920×1080 @ 30 Hz) en modo kiosco con Chrome.

Dos jugadores compiten en la misma pantalla — cada uno controla su paleta en su mitad. El primero en alcanzar **7 puntos** gana.

## Tecnologías

- HTML5 + Canvas 2D
- JavaScript ES6+ (sin dependencias)
- Diseñado exclusivamente para entrada táctil multitáctil

## Ejecución en desarrollo

Abrir `caucepingpong.html` en cualquier navegador moderno:

```
start caucepingpong.html
```

El juego se muestra en un área fija de 1920×1080 escalada proporcionalmente a la ventana. Se puede usar el mouse para controlar las paletas durante el desarrollo.

## Ejecución en target (modo kiosco)

```bash
google-chrome --kiosk --start-fullscreen --no-first-run \
  --disable-session-crashed-bubble --disable-restore-session-state \
  /home/ucaldas_cauce/Documentos/caucepingpong/caucepingpong.html
```

## Controles

| Entrada | Acción |
|---|---|
| Tocar/mover mitad izquierda | Mueve paleta del Jugador 1 |
| Tocar/mover mitad derecha | Mueve paleta del Jugador 2 |
| Botón ⟳ (centro superior) | Reiniciar partida |
| Botón ▶ (pantalla inicio) | Comenzar partida |
| Mouse (desarrollo) | Mueve paleta según la mitad |

## Configuración del entorno

Las rutas y parámetros específicos de cada entorno se centralizan en `config.json` (no versionado). Copiar `config.json.example` para crear el archivo local:

```powershell
Copy-Item config.json.example config.json
```

Luego editar `config.json` con los valores del entorno correspondiente.

### Campos de configuración

| Clave | Descripción |
|---|---|
| `remote.host` | IP del equipo Elo |
| `remote.user` | Usuario SSH en el target |
| `remote.docsPath` | Directorio remoto para los archivos del juego |
| `remote.desktopPath` | Directorio remoto para el acceso directo |
| `game.title` | Nombre de la aplicación |
| `game.htmlFile` | Nombre del archivo HTML principal |
| `game.iconFile` | Nombre del archivo de icono |

## Despliegue

Ejecutar el script de transferencia desde PowerShell:

```powershell
.\transfer.ps1
```

Para sobrescribir valores de `config.json` temporalmente:

```powershell
.\transfer.ps1 -Target 10.15.1.146 -User ucaldas_cauce
```

El script:
1. Lee `config.json` (si existe) o usa valores por defecto.
2. Genera el archivo `.desktop` con las rutas correctas.
3. Empaqueta y envía los archivos al target via SSH.
4. Extrae los archivos en las rutas configuradas y asigna permisos.

## Archivos

| Archivo | Descripción |
|---|---|
| `caucepingpong.html` | Juego completo (HTML, CSS, JS) |
| `config.json.example` | Ejemplo de configuración de entorno |
| `config.json` | Configuración real (no versionada en git) |
| `.gitignore` | Exclusiones de git |
| `transfer.ps1` | Script de despliegue al equipo Elo |
| `caucepingpong.desktop` | Acceso directo para Chrome kiosco (en el target) |
| `icon.png` | Icono de la aplicación |
| `GDD.md` | Documento de diseño del juego |
| `README.md` | Este archivo |

## Optimizaciones para hardware objetivo

Ver `GDD.md` para detalles completos. Resumen:

- Renderizado orientado a 30 Hz
- Física con delta-time
- Sin asignaciones de memoria en el bucle principal
- Canvas 2D sin alpha para mejor rendimiento
- Eventos táctiles con `passive: false` para baja latencia
- Modo kiosco visual con dimensiones virtuales fijas 1920×1080
