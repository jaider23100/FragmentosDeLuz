# Acta de planeación · Iteración 1

| Campo | Valor |
|---|---|
| Proyecto | Fragmentos de Luz · parcial final (versión 2.0.0) |
| Iteración | 1 de 4 |
| Fecha de planeación | 2026-12-01 (martes) |
| Duración | 1 día: martes 1 de diciembre |
| Asistentes | Jaider Villamizar (Product Owner), Camilo Vargas (Scrum Master), Kevin Yaruro (Developer), Diego Villamizar (Developer) |
| Marco | Scrum, con los mismos roles del parcial anterior |
| Velocidad anterior | Sprint 3 del parcial: 10 puntos terminados. Promedio de los 3 sprints del parcial: 24 puntos por sprint (72 puntos en total) |
| Release de la iteración | `v1.1.0` |

## Objetivo de la iteración

Dejar el juego listo para crecer a tres niveles: **pulido visual y de control** con al menos cinco técnicas medibles, **audio por los buses Master, Musica y SFX**, y **guardado v2** en `user://partida.cfg` con la tabla de las cinco mejores puntuaciones y su pantalla. Se cierra publicando la release `v1.1.0` con el ejecutable.

## Calendario del parcial final

| Iteración | Día | Objetivo | Release |
|---|---|---|---|
| 1 | Mar 1-dic | Pulido, buses de audio, guardado v2 y puntuaciones | `v1.1.0` |
| 2 | Mié 2-dic | Varios niveles, nivel 2 (Cuevas de Valdoria), continuar y seleccionar nivel; ronda 1 de playtesting | `v1.2.0` |
| 3 | Jue 3-dic | Nivel 3 (Torre de Morvak) y final de la historia; correcciones de la ronda 1; optimización | — |
| 4 | Vie 4-dic | Ronda 2 de playtesting; documento 2.0; manual técnico validado | `v2.0.0` (antes de las 6:00 p. m.) |

## Historias comprometidas (estimadas antes de construir)

Escala de puntos: 1, 2, 3, 5, 8. Técnica: planning poker. Los identificadores continúan los del parcial (HU-01 a HU-23).

| Historia | Descripción corta | Puntos | Responsable (autor del PR) | Revisor |
|---|---|---|---|---|
| HU-24 | Transición con fundido a negro entre pantallas | 2 | Jaider | Camilo |
| HU-25 | Tiempo de coyote y búfer de salto | 2 | Jaider | Camilo |
| HU-26 | Fondo del bosque con paralaje en tres capas | 2 | Camilo | Kevin |
| HU-27 | Buses de audio Master, Musica y SFX | 2 | Camilo | Kevin |
| HU-28 | Brillo (halo) en fragmentos, estandarte activo y altar | 2 | Kevin | Diego |
| HU-29 | Sacudida de cámara al recibir daño y partículas al vencer un enemigo | 3 | Kevin | Diego |
| HU-30 | Guardado v2 en `user://partida.cfg`: progreso, volumen y cinco mejores puntuaciones, con migración desde `config.cfg` | 5 | Diego | Jaider |
| HU-31 | Pantalla de tabla de puntuaciones desde el menú principal | 3 | Diego | Jaider |

**Total comprometido: 21 puntos.**

### Criterios de aceptación resumidos

- **HU-24:** Dado que el jugador cambia de pantalla, cuando pulsa un botón o termina una escena, entonces la pantalla se oscurece y se aclara (0,25 s cada parte) y un segundo clic durante el fundido no abre otra pantalla.
- **HU-25:** Dado que Aldric deja un borde, cuando el jugador pulsa saltar dentro del tiempo de coyote, entonces salta. Y dado que pulsa saltar justo antes de tocar el suelo, cuando aterriza dentro del búfer, entonces salta sin volver a pulsar.
- **HU-26:** Dado que el jugador avanza, cuando la cámara se mueve, entonces las tres capas del fondo se desplazan a velocidades distintas y sin cortes visibles.
- **HU-27:** Dado que el jugador abre Opciones, cuando mueve los controles de música o de efectos, entonces cambia el volumen del bus `Musica` o `SFX` con `linear_to_db()`; ambos buses envían a `Master`.
- **HU-28:** Dado un fragmento en el nivel, cuando está en pantalla, entonces tiene un halo cian que late. Y cuando se activa un estandarte o se restaura el Cristal, entonces su halo se enciende con un destello.
- **HU-29:** Dado que Aldric recibe daño, cuando pierde un corazón, entonces la cámara se sacude. Y cuando un enemigo es vencido, entonces suelta partículas.
- **HU-30:** Dado que el archivo de guardado no existe o está dañado, cuando el juego inicia, entonces arranca con los valores por defecto y sin errores. Y dado un archivo `config.cfg` del parcial, cuando el juego inicia, entonces conserva el récord y el volumen.
- **HU-31:** Dado que hay puntajes guardados, cuando el jugador abre «Puntuaciones», entonces ve los cinco mejores ordenados de mayor a menor.

## Trabajo previo declarado

El fundido (HU-24), el paralaje (HU-26) y el halo (HU-28) se **prototiparon el 25-nov-2026** en la copia local del proyecto, antes de esta planeación y fuera del repositorio. Las estimaciones de esta acta cubren lo que falta para terminarlas: integrarlas al repositorio por PR revisado, agregar sus pruebas y documentarlas. El resto de historias no se ha empezado.

## Definición de terminado

1. El cambio entra a `main` por un PR revisado y aprobado por el revisor asignado, con un comentario sobre el código.
2. El título del PR sigue Conventional Commits, por ejemplo `feat(audio): agrega bus SFX`, y se revisa antes del squash (hallazgo G2-02).
3. Las pruebas GUT pasan por línea de comandos y la historia tiene al menos una prueba o un caso funcional.
4. El proyecto abre y corre con F5 sin errores en el panel Debugger.
5. El tablero muestra la historia en «Terminado» y la matriz de trazabilidad tiene su fila.

## Riesgos identificados

| Riesgo | Respuesta |
|---|---|
| Tiempo: 4 días para tres niveles, dos rondas de playtesting y el documento | Una iteración por día; si el jueves se complica, el jefe del nivel 3 se simplifica a un solo patrón de ataque |
| Faltan testers externos (G2-01: en el parcial hubo 4) | Desde hoy el equipo consigue 6 personas para el miércoles y 6 para el viernes, contando una de reserva por día |
| Un integrante no sube sus PR o revisiones del día | El Scrum Master revisa el tablero al cierre de cada día; nadie puede quedar sin PR ni revisiones |
| Cambiar el nombre del bus `Efectos` a `SFX` rompe referencias | Se buscan todas las referencias y se ejecutan las pruebas antes del PR |

## Tareas del día que no son historias

- Conseguir los testers externos de las rondas 1 y 2 (todo el equipo).
- Conseguir una persona externa que siga el manual técnico el viernes (Camilo).
- Publicar la release `v1.1.0` con el ejecutable al cerrar la iteración (Diego).

## Cierre (se diligencia al terminar la iteración)

Terminado: 21 de 21 puntos (HU-24 a HU-31) · Desviación: 0 · Release `v1.1.0` publicada el 2026-12-01 con el ejecutable. PR: #58 a #66.
