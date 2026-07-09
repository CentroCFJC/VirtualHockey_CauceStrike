# GDD — CAUCE STRIKE

## Plataforma objetivo

| Aspecto | Especificación |
|---|---|
| Equipo | Elo Touch Solutions ECMG2 Refresh |
| SO | Linux Mint 22.3 (Zena), kernel 6.17 |
| Navegador | Google Chrome 149 |
| Display | 1920×1080 @ **30 Hz** (pantalla táctil Elo 55") |
| CPU | Intel Core i5-4590S (4C/4T, 3.0–3.7 GHz, AVX2) |
| RAM | 4 GB DDR3 (~2.5 GB libres) |
| GPU | Intel HD Graphics (Haswell, integrada) |
| Almacenamiento | HDD 320 GB |
| Entrada | Táctil multitáctil nativa (Pointer Events / Touch Events) |
| Modo de ejecución | Linux autologin → Chrome kiosco |

## Restricciones clave

- Pantalla **30 Hz**: renderizar a mayor tasa desperdicia recursos. El bucle debe apuntar a estabilidad, no a FPS máximos.
- **Sin GPU dedicada**: evitar WebGL pesado, mantener todo en Canvas 2D optimizado.
- **Multitáctil real**: dos jugadores simultáneos, cada uno en su mitad de pantalla. No asumir mouse/teclado.
- **Exposición pública**: el juego funciona sin supervisión durante jornadas completas. Cero fugas de memoria, sin degradación con el uso prolongado.

## Objetivos de optimización (prioridad)

1. **Latencia táctil mínima** — el movimiento del jugador debe responder al instante.
2. **Física delta-time** — estable independientemente de la tasa de refresco real.
3. **Renderizado eficiente** — un solo `requestAnimationFrame`, sin sombras CSS ni filtros costosos.
4. **Sin GC en bucle** — reutilizar objetos, evitar `new` y arrays temporales dentro del frame.
5. **Funcionamiento 24/7** — sin acumulación de memoria, sin pérdida de rendimiento con el tiempo.

## Convenciones técnicas

- ES6+ sin transpilación (Chrome 149).
- `requestAnimationFrame` como bucle principal.
- Canvas 2D con `alpha: false`.
- Separación lógica → renderizado dentro del mismo loop.
- Todos los controles exclusivamente táctiles.

## Mecánica base

| Elemento | Valor |
|---|---|
| Puntos para ganar | 7 |
| Velocidad máxima del disco | 25 px/frame (escalado) |
| Radio jugador | 85 px |
| Radio disco | 40 px |
| Restitución colisión | 0.8 |
| Factor de aceleración al golpear | 1.08× |
| Fricción del disco | 0.999×/frame |

## Modo Kiosco Visual (desarrollo)

El juego incorpora un modo de visualización fijo que emula la pantalla Elo:

- El área de juego mide siempre **1920×1080** (dimensiones virtuales), independientemente de la resolución del monitor de desarrollo.
- El canvas y todos los elementos HTML (marcadores, overlays, botones) se renderizan dentro de un contenedor escalado proporcionalmente con `transform: scale()`.
- Si la ventana del navegador es más grande que 1920×1080, aparecen márgenes alrededor del juego.
- Si la ventana es más pequeña, el juego se reduce uniformemente sin deformarse.
- Las coordenadas de entrada (táctil y mouse) se convierten automáticamente del espacio de pantalla al espacio virtual de 1920×1080.
- No hay comportamiento responsive: los tamaños y posiciones de todos los elementos son fijos en coordenadas virtuales.

### Constantes del modo kiosco (en `caucepingpong.html`)

```js
const VIRTUAL_WIDTH  = 1920;
const VIRTUAL_HEIGHT = 1080;
```

### Archivos del proyecto

| Archivo | Descripción |
|---|---|
| `caucepingpong.html` | Juego completo (HTML, CSS, JS en un solo archivo) |
| `config.json` | Configuración de entorno (no版本ada en git) |
| `config.json.example` | Ejemplo de configuración con valores por defecto |
| `transfer.ps1` | Script de despliegue al equipo Elo (usa `config.json`) |
| `caucepingpong.desktop` | Acceso directo para Chrome kiosco en el target |
| `icon.png` | Icono de la aplicación |
| `GDD.md` | Este documento |
| `README.md` | Instrucciones de uso y desarrollo |
