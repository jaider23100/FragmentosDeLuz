# Acta de planeación · Iteración 4

| Campo | Valor |
|---|---|
| Proyecto | Fragmentos de Luz · parcial final (versión 2.0.0) |
| Iteración | 4 de 4 |
| Fecha de planeación | 2026-12-03 (jueves) |
| Duración | Del jueves 3 al viernes 4 de diciembre (entrega: viernes 4, 6:00 p. m.) |
| Asistentes | Jaider Villamizar (Product Owner), Camilo Vargas (Scrum Master), Kevin Yaruro (Developer), Diego Villamizar (Developer) |
| Velocidad anterior | Iteración 1: 21 de 21 · Iteración 2: 20 de 20 · Iteración 3: 22 de 22 puntos |
| Release de la iteración | `v2.0.0` |

## Revisión de la iteración 3

- **Terminado:** 7 de 7 historias (HU-38 a HU-44), 22 de 22 puntos, sin desviación.
- **PR revisados:** #82 (acta) y #90 a #96.
- **Producto:** el juego tiene el nivel 3 · Torre de Morvak, el jefe Morvak con 3 fases, su barra de vida y el final verdadero. La campaña tiene 3 niveles completos.
- **Pruebas:** 92 de 92 GUT.
- **Rendimiento (HU-44, PR #96, tipo `perf`):** las mediciones se hicieron con V-Sync desactivada. En la transición al nivel 3, el peor cuadro bajó de unos 268 ms a unos 13 ms. La sala del jefe ya tenía margen de sobra (más de 1.400 FPS) y queda como control. El detalle está en `docs/rendimiento/ficha_rendimiento_v2.md`, con un hallazgo abierto: el tirón aislado del primer orbe en un arranque en frío.

## Resultados de la ronda 1 de playtesting (2026-12-02, `v1.2.0`)

Hubo cinco testers externos (P1 a P5). El registro completo está en `docs/playtesting/ronda1/registro_sesiones.md`.

- T1 y T3: 5 de 5. T2 (terminar el nivel 1) y T4 (continuar al nivel 2): 3 de 5.
- Muertes anotadas: barranco del nivel 1 (P1, P2, P3) y abismo del nivel 2 (P4, P5).
- SUS promedio **48,0** (46,7 sin las dos respuestas en línea recta), por debajo de 68.

### Estimación de los hallazgos (antes de corregirlos)

| Hallazgo | Severidad | Causa probable (revisada en el diseño del nivel) | Historia | Puntos |
|---|---|---|---|---|
| PT-01 Barranco del nivel 1 | Alta | El foso con púas mide 3 bloques de hondo (48 px) y un salto simple sube unos 42 px. Sin doble salto no se sale del foso, y las púas quitan corazones mientras se tocan. El cartel que enseña el doble salto está **después** del foso. | HU-45 | 2 |
| PT-02 Abismo del nivel 2 | Media | No hay checkpoint antes del abismo (el primero está después). Cada caída hace repetir la zona 1, y la segunda plataforma móvil es la más rápida (1,8 s). | HU-46 | 2 |
| PT-03 SUS bajo | Media | Sale sobre todo de PT-01 y PT-02; se vuelve a medir en la ronda 2 | HU-49 | (en la ronda 2) |
| PT-04 y PT-05 Protocolo | Baja | T4 depende de T2; hubo SUS en línea recta y faltaron tiempos y datos cualitativos | HU-47 | 1 |

## Objetivo de la iteración

Corregir los hallazgos de la ronda 1, publicar la **`v2.0.0`**, hacer la **ronda 2 de playtesting** con cinco testers externos **nuevos** sobre la versión corregida y entregar el **documento v2.0**, con el manual técnico validado por una persona externa.

## Historias comprometidas (estimadas antes de construir)

Se usa la escala 1, 2, 3, 5, 8 por planning poker. La rotación de revisores de la iteración 4 es: Kevin revisa a Camilo, Diego a Kevin, Camilo a Jaider y Jaider a Diego.

| Historia | Descripción corta | Puntos | Responsable (autor del PR) | Revisor |
|---|---|---|---|---|
| HU-45 | PT-01: el cartel del doble salto antes del foso, y un foso del que se pueda salir o que no atrape al caballero | 2 | Camilo | Kevin |
| HU-46 | PT-02: checkpoint antes del abismo y plataformas móviles más fáciles de alcanzar | 2 | Kevin | Diego |
| HU-47 | Kit de la ronda 2 con las mejoras de protocolo (T4 independiente de T2, revisión del SUS, tiempos y preguntas en voz alta) | 1 | Jaider | Camilo |
| HU-48 | Release `v2.0.0`: versión, CHANGELOG, tag anotado y ejecutable | 2 | Diego | Jaider |
| HU-49 | Ronda 2 de playtesting con 5 testers externos nuevos sobre la `v2.0.0` y su registro | 3 | Todos (registro: Jaider) | Equipo |
| HU-50 | Documento v2.0 (capítulo 8 con G2-01 a G2-04, verificación de afirmaciones, casos, trazabilidad, métricas y retrospectiva) y validación externa del manual técnico | 5 | Todos | Equipo |

**Total comprometido: 15 puntos.** Es menos que en las iteraciones anteriores (21, 20 y 22) porque la ronda 2 y el documento dependen de personas externas y del plazo de entrega.

### Criterios de aceptación resumidos

- **HU-45:** Dado el barranco del nivel 1, cuando el caballero llega al foso, entonces ya pasó por el cartel que enseña el doble salto y la embestida. Y si cae al foso, entonces puede salir o reaparece antes del foso, sin perder todas las vidas atrapado.
- **HU-46:** Dado el abismo del nivel 2, cuando el caballero cae, entonces reaparece en un checkpoint antes del abismo y no al comienzo del nivel. Además, las plataformas móviles se alcanzan con un salto simple.
- **HU-47:** Dado el kit de la ronda 2, cuando el observador lo sigue, entonces mide T4 aunque el tester no haya terminado el nivel 1, anota los tiempos de cada tarea, revisa el SUS al recibirlo y hace las preguntas abiertas en voz alta.
- **HU-48:** Dado el tag `v2.0.0`, cuando se descarga el ejecutable de la release, entonces abre sin Godot y muestra la versión 2.0.0.
- **HU-49:** Dado cinco testers nuevos, cuando juegan la `v2.0.0` con el kit de la ronda 2, entonces sus datos quedan en `docs/playtesting/ronda2/` y se comparan con la ronda 1 (tareas, muertes por zona y SUS).
- **HU-50:** Dado el documento v2.0, cuando se revisa contra la guía, entonces responde los hallazgos G2-01 a G2-04 y cada afirmación tiene su evidencia. Además, el manual técnico tiene la constancia de la persona externa que lo siguió.

### Orden de integración

1. HU-45, HU-46 y HU-47 en paralelo (son archivos distintos).
2. HU-48 (release `v2.0.0`) con las correcciones ya integradas.
3. HU-49 (ronda 2) sobre la `v2.0.0` publicada.
4. HU-50 (documento) con los resultados de la ronda 2; el PDF se exporta al final.

## Definición de terminado

Es la misma de las iteraciones anteriores: el PR se revisa con comentario, el título del commit sigue Conventional Commits y las pruebas quedan en verde. Además, las correcciones de la ronda 1 se comprueban en el juego en el lugar del hallazgo antes del merge.

## Riesgos

| Riesgo | Respuesta |
|---|---|
| No conseguir cinco testers nuevos a tiempo para la ronda 2 | Se buscan desde hoy; la sesión dura de 20 a 25 minutos y puede hacerse el viernes en la mañana. Si faltan, se declara cuántos hubo, sin completar con datos inventados |
| La release `v2.0.0` se retrasa y empuja la ronda 2 | Las correcciones son pequeñas (4 puntos) y van primero; la release sale apenas se integran |
| El documento queda para el final (hallazgo G2-04) | Se escribe en paralelo desde hoy con lo que ya está terminado; al final solo se agrega la ronda 2 y se exporta el PDF |

## Cierre (se diligencia al terminar la iteración)

Terminado: 15 de 15 puntos (HU-45 a HU-50; HU-50 se cierra con la entrega del PDF) · Desviación: dentro de HU-50 la validación externa del manual técnico no quedó registrada (Anexo H) y los casos de prueba funcionales quedaron en 20 de los 30 pedidos · Causa: el plazo de entrega; la ronda 2 de playtesting ocupó el tiempo disponible con personas externas, y los datos de la validación no se registraron antes de exportar el documento.
