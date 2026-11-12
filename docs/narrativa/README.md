# Narrativa del nivel Bosque Marchito

Entregables del taller **«Historia del juego, guion jugable y storyboard»** (Diseño Multimedia y Videojuegos, FESC) aplicados a **Fragmentos de Luz**, sobre el build v1.0.0 en Godot 4.5.

- **Nivel:** Bosque Marchito (`res://scenes/niveles/nivel_bosque.tscn`), con su introducción (`intro.tscn`) y su cierre (`final.tscn`).
- **Equipo (Grupo 2):** Jaider Villamizar (Product Owner), Camilo Vargas (Scrum Master), Kevin Yaruro y Diego Villamizar (Developers).

## Archivos

| # | Archivo | Contenido |
|---|---|---|
| 1 | [01_premisa_personajes.md](01_premisa_personajes.md) | Logline, ficha de Sir Aldric, el Guardián y Morvak, y la revisión de las tres relaciones |
| 2 | [02_estructura_curva.md](02_estructura_curva.md) · [curva_tension.png](curva_tension.png) | Seis momentos clave (B1 a B6) en tres actos y la curva de tensión y dificultad |
| 3 | [03_guion_jugable.md](03_guion_jugable.md) | ESC-01 «La llamada del Guardián» (intro) y ESC-02 «El último fragmento» (clímax y desenlace) |
| 4 | [04_storyboard.pdf](04_storyboard.pdf) · [editables/](editables/) | Ocho viñetas (V01 a V08) con capturas anotadas del build y su pie; capturas originales y anotadas en PNG |
| 5 | [05_mapa_godot_assets.md](05_mapa_godot_assets.md) | Viñeta → escena, nodo y clase de Godot 4.5 → evento → prueba; propuestas PN-01 a PN-06; inventario de assets AS-01 a AS-16 |
| 6 | [06_trazabilidad.md](06_trazabilidad.md) | Matriz historia → requisito → escena → prueba → evidencia, y revisión de coherencia |

## Decisiones principales

1. **Un solo nivel, cinco zonas.** El nivel ya enseña una mecánica por zona, así que cada momento clave coincide con una zona y su fragmento. No se inventó contenido que el juego no tiene.
2. **El antagonista no aparece.** Morvak actúa por sus consecuencias: las criaturas de sombra, el bosque apagado y los fragmentos dispersos. No hay jefe final porque está fuera del alcance definido en el parcial.
3. **El clímax no enseña nada nuevo.** La zona 5 solo pide salto, doble salto e impulso, que se aprenden en B2 y se practican en B3. La zona 4 funciona como respiro: cambia reflejos por observación y deja el estandarte 2 justo antes del clímax.
4. **Información sin depender del sonido.** Toda la historia está en texto, y cada efecto de sonido tiene una señal visual equivalente (contador, corazones, altar, partículas del viento).
5. **Capturas del build, no montajes.** El storyboard usa capturas reales de v1.0.0, tomadas con una herramienta que coloca al caballero en cada punto. No son partidas jugadas y así se indica en el PDF. Las marcas amarillas son anotaciones del equipo y las rojas señalan un hallazgo.

## Implementado frente a propuesto

| Implementado y validado en v1.0.0 | Propuesto para la fase de mejoras |
|---|---|
| Intro de 4 textos y final de 3 (`PantallaNarrativa`) | PN-01: objetivo escrito en el HUD al empezar |
| 3 carteles con el Guardián y los tutoriales | PN-02: que se vean las púas del foso de la zona 2 (hallazgo de V03) |
| 5 fragmentos con contador `N/5` | PN-03: que el bosque se aclare con cada fragmento |
| Santuario con mensaje de faltantes y Cristal restaurado | PN-04: que el Guardián hable en el santuario incompleto |
| 2 estandartes, caída con reaparición, Reintentar sin intro | PN-05: que el nivel se ilumine al restaurar el Cristal |
| Victoria con puntaje y récord guardado | PN-06: indicador de qué fragmentos faltan |

Las pruebas de lo implementado son las 42 pruebas GUT (`test/unit/`) y los casos funcionales CP-01 a CP-20 del documento del parcial. Las de lo propuesto están definidas en `05` y `06` y se ejecutarán cuando se implemente.

## Lista de chequeo (sección 8.8 del taller)

| Criterio | Estado | Dónde se comprueba |
|---|---|---|
| Premisa y personajes | Sí | `01`: meta comprobable (5 fragmentos + santuario), conflicto, consecuencias, tono y acción relacionada |
| Estructura | Sí | `02`: planteamiento, escalada, clímax preparado y desenlace |
| Curva | Sí | `02` y `curva_tension.png`: tensión y dificultad justificadas, respiro en B4, reintento y desvío |
| Guion de dos escenas | Sí | `03`: ESC-01 y ESC-02 con disparador, acción, respuesta, salida, fallo y reentrada |
| Storyboard | Sí | `04_storyboard.pdf`: 8 viñetas con cámara, acción, señal, audio y transición |
| Viabilidad Godot 4.5 | Sí | `05`: clases nativas separadas de los nombres propios; eventos y estados reales |
| Assets | Sí | `05`: inventario con archivo, uso, origen, licencia y estado |
| Coherencia y trazabilidad | Sí | `06`: historia → RF → escena → prueba → evidencia |
| Repositorio y evidencia | Sí | Esta carpeta, con editables, exportaciones, este README, el commit y su enlace |
| Comprensión del equipo | Por ajustar | Cada integrante debe explicar en clase una decisión, una transición y una correspondencia técnica |

## Cierre del equipo

- **Mejora prioritaria:** PN-03 junto con PN-05, para que el bosque recupere la luz dentro del juego. Es la única promesa de la historia que hoy solo se cuenta con texto (`06`, sección 3). PN-02 va antes porque es un arreglo corto de un problema real de legibilidad.
- **Responsable de consolidarla:** Jaider Villamizar (Product Owner).
- **Archivos afectados:** `scenes/niveles/nivel_bosque.tscn`, `scripts/niveles/nivel_bosque.gd` y `scenes/ui/hud.tscn`.
