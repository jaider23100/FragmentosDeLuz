# Acta de planeación · Iteración 2

| Campo | Valor |
|---|---|
| Proyecto | Fragmentos de Luz · parcial final (versión 2.0.0) |
| Iteración | 2 de 4 |
| Fecha de planeación | 2026-12-01 (martes, al cierre de la iteración 1) |
| Duración | 1 día: miércoles 2 de diciembre |
| Asistentes | Jaider Villamizar (Product Owner), Camilo Vargas (Scrum Master), Kevin Yaruro (Developer), Diego Villamizar (Developer) |
| Velocidad anterior | Iteración 1: 21 puntos comprometidos, 21 terminados |
| Release de la iteración | `v1.2.0` |

## Revisión de la iteración 1

- **Terminado:** 8 de 8 historias (HU-24 a HU-31), 21 de 21 puntos, sin desviación.
- **PR revisados:** #49 y #58 a #66, todos con aprobación y comentario de otro integrante.
- **Release:** `v1.1.0` publicada con el ejecutable (tag anotado sobre el commit del PR #66).
- **Pruebas:** 59 de 59 GUT en verde.
- **Qué mejorar:** con un solo commit, el *Squash and merge* propone el mensaje del commit y no el título del PR. El revisor debe dejar el título en Conventional Commits antes de confirmar (PR #60, hallazgo G2-02).

## Objetivo de la iteración

Convertir el juego de un nivel en una **campaña con progresión**: estructura común para varios niveles, el **nivel 2 · Cuevas de Valdoria** con dos elementos nuevos (plataformas móviles y lámparas de cristal), la historia que une el nivel 1 con el 2, y **continuar o seleccionar nivel** desde el menú. Además se hace la **ronda 1 de playtesting** con cinco testers externos sobre la `v1.1.0` publicada. Se cierra con la release `v1.2.0`.

## Diseño del nivel 2 · Cuevas de Valdoria

- **Historia:** al restaurar el Cristal, su luz revela el rastro de Morvak bajo la montaña. Aldric baja a las cuevas, donde la sombra apagó las tres lámparas de cristal que alumbraban el camino.
- **Meta:** encender las 3 lámparas y llegar a la salida.
- **Elementos nuevos:** plataformas móviles y lámparas de cristal. Cada lámpara encendida aclara la cueva un paso.
- **Enemigos y física:** slimes y murciélagos; se reutilizan la roca y el viento.
- **Dificultad por zona (1 a 5):** 2 → 3 → 4 → 3 → 4.

## Historias comprometidas (estimadas antes de construir)

Escala de puntos: 1, 2, 3, 5, 8, por planning poker. La rotación de revisores es la de la iteración 2: Jaider revisa a Kevin, Camilo a Diego, Kevin a Jaider y Diego a Camilo.

| Historia | Descripción corta | Puntos | Responsable (autor del PR) | Revisor |
|---|---|---|---|---|
| HU-32 | Estructura de varios niveles: clase base `Nivel`, progresión en `GestorEscenas`, objetivo por nivel en `EstadoJuego` y puntaje acumulado de la campaña | 5 | Jaider | Kevin |
| HU-33 | Plataformas móviles (`AnimatableBody2D`) | 3 | Kevin | Jaider |
| HU-34 | Lámpara de cristal: se enciende al tocarla, cuenta para la meta del nivel y aclara la cueva | 2 | Kevin | Jaider |
| HU-35 | Nivel 2 · Cuevas de Valdoria: terreno, zonas, enemigos, lámparas, carteles y salida | 5 | Camilo | Diego |
| HU-36 | Historia entre niveles: pantalla narrativa al pasar del nivel 1 al 2 | 2 | Camilo | Diego |
| HU-37 | Continuar y seleccionar nivel en el menú principal, con los niveles desbloqueados | 3 | Diego | Camilo |

**Total comprometido: 20 puntos** (velocidad anterior: 21).

### Criterios de aceptación resumidos

- **HU-32:** Dado que termino el nivel 1, cuando se completa, entonces se desbloquea el nivel 2, se guarda el progreso y la partida sigue con el puntaje acumulado. Y dado un nivel con N objetivos, cuando los reúno, entonces se cumple su condición de victoria.
- **HU-33:** Dado una plataforma móvil, cuando el caballero está encima, entonces lo transporta en su recorrido sin que atraviese el suelo ni se quede atrás.
- **HU-34:** Dado una lámpara apagada, cuando el caballero la toca, entonces se enciende con su halo, el contador del HUD suma 1 y la cueva se aclara un paso.
- **HU-35:** Dado el nivel 2, cuando se juega de principio a fin, entonces tiene las 3 lámparas, plataformas móviles, enemigos, estandartes y una salida que solo se abre con las 3 lámparas encendidas.
- **HU-36:** Dado que termino el nivel 1, cuando se restaura el Cristal, entonces una pantalla de texto cuenta que el rastro de Morvak lleva a las cuevas y luego empieza el nivel 2.
- **HU-37:** Dado que tengo el nivel 2 desbloqueado, cuando abro el menú, entonces «Continuar» me lleva al nivel 2 y «Seleccionar nivel» solo muestra los niveles desbloqueados.

### Orden de integración del día

1. HU-32 (base de todo lo demás).
2. HU-33 y HU-34 (elementos del nivel 2), y HU-37 en paralelo.
3. HU-35 (usa las plataformas y las lámparas).
4. HU-36 (conecta el final del nivel 1 con el nivel 2).
5. Release `v1.2.0`.

## Ronda 1 de playtesting

- **Build:** `v1.1.0`, ya publicada en la release del repositorio.
- **Participantes:** 5 testers externos al grupo (P1 a P5) y una persona de reserva. Consentimiento y anonimato con códigos; no se publican nombres.
- **Tareas:** T1 iniciar una partida nueva, T2 terminar el nivel 1, T3 ajustar el volumen de música, T4 cerrar y volver a abrir el juego y revisar las puntuaciones.
- **Métricas:** éxito por tarea, tiempo, errores, muertes por zona y cuestionario SUS.
- **Evidencia:** hojas en `docs/playtesting/ronda1/`. Los hallazgos se convierten en issues y se corrigen en la iteración 3.

## Otras tareas del día

- ADR-001 a ADR-005 en `docs/adr/` (Jaider, con revisión de Kevin).
- Release `v1.2.0` con el ejecutable (Kevin, con revisión de Jaider).

## Definición de terminado

Es la misma de la iteración 1. Se agrega una regla: **antes de confirmar el *Squash and merge*, el revisor comprueba que el título del commit sea el del PR.**

## Riesgos

| Riesgo | Respuesta |
|---|---|
| HU-32 cambia el núcleo (escenas y estado) y puede romper el nivel 1 | Va primero, y las 59 pruebas existentes deben seguir en verde antes de fusionarla |
| No llegan los 5 testers de la ronda 1 | Se citan 6, contando una persona de reserva; si faltan, se declara con su causa y no se inventan datos |
| El nivel 2 no alcanza a quedar completo en un día | Se prioriza un recorrido jugable de principio a fin con los dos elementos nuevos; la decoración queda para la iteración 3 |

## Cierre (se diligencia al terminar la iteración)

Terminado: 20 de 20 puntos (HU-32 a HU-37) · Desviación: 0 · Release `v1.2.0` publicada el 2026-12-02 con el ejecutable; ADR-005 a ADR-007 (#81). PR: #74 a #81. La ronda 1 de playtesting quedó programada para el mismo día sobre la v1.2.0.
