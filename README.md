# CAUCE STRIKE 🏓

Juego de ping-pong multijugador local para pantalla táctil, diseñado para ejecutarse en **Elo Touch Solutions ECMG2 Refresh** (1920×1080 @ 30 Hz) en modo kiosco con Chrome.

Dos jugadores compiten en la misma pantalla — cada uno controla su paleta en su mitad. El primero en alcanzar **7 puntos** gana.

## Tecnologías

- HTML5 + Canvas 2D
- JavaScript ES6+ (sin dependencias)
- Diseñado exclusivamente para entrada táctil multitáctil

## Ejecución

Abrir `caucepingpong.html` en Google Chrome (modo kiosco recomendado):

```bash
google-chrome --kiosk --start-fullscreen path/to/caucepingpong.html
```

## Controles

- **Jugador 1** — mitad izquierda de la pantalla
- **Jugador 2** — mitad derecha de la pantalla
- **Botón ⭮** — reiniciar partida (vuelve a la pantalla de inicio)
- **Botón ⛶** — alternar pantalla completa

## Archivos

| Archivo | Descripción |
|---|---|
| `caucepingpong.html` | Juego completo (HTML, CSS, JS en un solo archivo) |
| `GDD.md` | Documento de diseño con especificaciones del hardware objetivo |

## Optimizaciones para hardware objetivo

Ver `GDD.md` para detalles completos. Resumen:

- Renderizado orientado a 30 Hz
- Física con delta-time
- Sin asignaciones de memoria en el bucle principal
- Canvas 2D sin alpha para mejor rendimiento
- Eventos táctiles con `passive: false` para baja latencia
