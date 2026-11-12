# 06 · Matriz de trazabilidad: historia → requisito → escena → prueba

Cada fila sigue una intención de la historia hasta el build: **historia / escena / viñeta → requisito → archivo y nodo → prueba → evidencia → estado**.

- **RF-xx:** requisitos funcionales del documento del parcial (capítulo 3), ya implementados en v1.0.0.
- **RF-N01 a RF-N06:** requisitos narrativos nuevos que salen de este taller. Corresponden a las propuestas PN-01 a PN-06 de `05_mapa_godot_assets.md`.
- **Evidencias:** las capturas de los casos funcionales están en `docs/evidencias/casos_funcionales/` del repositorio, subidas en el PR del documento final.

## 1. Lo que ya está en el juego

| Historia / escena / viñeta | Requisito | Archivo / nodo | Prueba | Evidencia | Estado |
|---|---|---|---|---|---|
| Morvak rompe el Cristal y Aldric jura recuperarlo · ESC-01 / V01 | RF-16: el sistema debe mostrar la historia en texto al empezar la partida | `intro.tscn` / `Intro` (`PantallaNarrativa`) | GUT `test_la_introduccion_tiene_cuatro_pantallas_y_avanza`; CP-16 | [E-16_intro.png](../evidencias/casos_funcionales/E-16_intro.png) | Validado |
| El Guardián da la meta y los controles · ESC-01 / V02 | RF-16: el sistema debe mostrar el texto de un cartel cuando el caballero entra en su área | `nivel_bosque.tscn` / `Cartel1` (`Area2D`) → `Hud/TextoCartel` | CP-16 | Viñeta V02 de `04_storyboard.pdf` | Validado |
| Recuperar los cinco fragmentos es la meta · V02 a V06 | RF-11 y RF-14: el sistema debe sumar 1 fragmento y 100 puntos al recogerlo y mostrar el contador en el HUD | `fragmento.tscn` / `Fragmento` (`Area2D`); `hud.tscn` / `EtiquetaFragmentos` (`Label`) | GUT `test_hud_se_actualiza_al_recoger_un_fragmento`; CP-11, CP-14 | [E-11.png](../evidencias/casos_funcionales/E-11.png), [E-13_3de5.png](../evidencias/casos_funcionales/E-13_3de5.png) | Validado |
| Los abismos castigan, los estandartes permiten volver · V03, V05 | RF-06: el sistema debe restar 1 corazón al caer al vacío y hacer reaparecer al caballero en el último estandarte tocado | `nivel_bosque.gd` / `NivelBosque._comprobar_caida()`; `Checkpoint1`, `Checkpoint2` (`Area2D`) | GUT `test_caida_ignora_invulnerabilidad_y_usa_checkpoint`, `test_sin_checkpoint_reaparece_en_el_inicio`; CP-06 | [E-06.png](../evidencias/casos_funcionales/E-06.png) | Validado |
| «El aliento del bosque» eleva a Aldric · V04 | RF-10: el sistema debe empujar hacia arriba al caballero mientras está dentro de la corriente | `nivel_bosque.tscn` / `Viento` (`Area2D`) | GUT `test_viento_aplica_y_quita_su_fuerza_al_caballero`; CP-10 | [E-10.png](../evidencias/casos_funcionales/E-10.png) | Validado |
| Las ruinas se usan como escalón · V05 | RF-09: el sistema debe desplazar la roca cuando el caballero la empuja | `roca.tscn` / `Roca` (`RigidBody2D`) | CP-09 (repetido tras corregir DF-06) | [E-09_reintento_empujando.png](../evidencias/casos_funcionales/E-09_reintento_empujando.png), [E-09_en_la_cornisa.png](../evidencias/casos_funcionales/E-09_en_la_cornisa.png) | Validado |
| El clímax exige lo aprendido · ESC-02 / V06 | RF-02 y RF-03: el sistema debe permitir un doble salto y un impulso por salto | `caballero.tscn` / `Caballero` (`CharacterBody2D`) | GUT `test_doble_salto_solo_una_vez_en_el_aire`, `test_dash_en_el_aire_solo_una_vez_por_salto`; CP-02, CP-03 | [E-02.png](../evidencias/casos_funcionales/E-02.png), [E-03.png](../evidencias/casos_funcionales/E-03.png) | Validado |
| Sin los cinco fragmentos el Cristal no vuelve · ESC-02 / V07, desvío | RF-13: el sistema debe mostrar cuántos fragmentos faltan si el caballero toca el santuario incompleto | `santuario.tscn` / `Santuario` (`Area2D`) → `Hud/Mensaje` | GUT `test_santuario_no_se_restaura_con_fragmentos_faltantes`, `test_mensaje_de_fragmentos_faltantes_en_singular_y_plural`; CP-13 | [E-13_santuario_2de5.png](../evidencias/casos_funcionales/E-13_santuario_2de5.png) | Validado |
| La luz vuelve al restaurar el Cristal · ESC-02 / V07, V08 | RF-13 y RF-16: el sistema debe completar el nivel con 5 fragmentos y mostrar el final y la victoria | `Santuario.intentar_restaurar()` → `EstadoJuego.completar_nivel()`; `final.tscn`; `victoria.tscn` | GUT `test_santuario_completa_el_nivel_con_los_cinco_fragmentos`, `test_victoria_muestra_el_puntaje_final_con_bono`; CP-13 | [E-13_final.png](../evidencias/casos_funcionales/E-13_final.png), [E-13_victoria.png](../evidencias/casos_funcionales/E-13_victoria.png) | Validado |
| Fallar no obliga a ver otra vez la historia · reintento | RF-13: el sistema debe ofrecer Reintentar al perder y cargar el nivel sin la intro | `derrota.tscn` / `BotonReintentar` (`Button`) → `GestorEscenas.NIVEL` | CP-05 | [E-05_derrota.png](../evidencias/casos_funcionales/E-05_derrota.png) | Validado |

## 2. Lo propuesto por el taller (fase de mejoras)

| Historia / escena / viñeta | Requisito nuevo | Archivo / nodo previsto | Prueba prevista | Evidencia | Estado |
|---|---|---|---|---|---|
| La meta debe entenderse sin leer la intro · ESC-01 / V02 | RF-N01: el sistema debe mostrar «Recupera los 5 fragmentos del Cristal» al empezar el nivel y ocultarlo al recoger el primero | `hud.tscn` / `Objetivo` (`Label`) | GUT nueva sobre `Hud` | Pendiente | Propuesto |
| El peligro del barranco debe verse · V03 | RF-N02: el sistema debe mostrar las púas del foso de la zona 2 dentro de la cámara | `nivel_bosque.tscn` / `Puas1`–`Puas3` (`Area2D`) | CP-05 repetido con captura | Pendiente (hallazgo en V03) | Propuesto |
| La luz vuelve poco a poco · V02 a V07 | RF-N03: el sistema debe aclarar el color del nivel cada vez que se recoge un fragmento | `nivel_bosque.tscn` / `Fondo` (`ColorRect`), `Terreno` y `Decoracion` (`TileMapLayer`) + `Tween` | GUT nueva: brillo con 5 > brillo con 0 | Pendiente | Propuesto |
| El Guardián acompaña hasta el final · ESC-02 / V07 | RF-N04: el sistema debe mostrar «Guardián: aún faltan N fragmentos» al tocar el santuario incompleto | `santuario.gd` / `Santuario`; `hud.tscn` / `Mensaje` (`Label`) | GUT nueva sobre el texto del santuario | Pendiente | Propuesto |
| El bosque recupera la vida dentro del juego · ESC-02 / V07 → V08 | RF-N05: el sistema debe iluminar el nivel durante 1,2 s tras restaurar el Cristal, antes del final | `nivel_bosque.gd` / `NivelBosque` (`Node2D`) + `Tween` | CP-13 repetido con captura | Pendiente | Propuesto |
| El desvío no debe ser a ciegas · V07 (desvío) | RF-N06: el sistema debe indicar en el HUD cuáles de los fragmentos F1 a F5 faltan | `hud.tscn` / indicador (`HBoxContainer` con 5 `TextureRect`) | GUT nueva: con F1 y F3 recogidos se marcan solo esos | Pendiente | Propuesto |

## 3. Comprobación de coherencia (sección 8.4.1 del taller)

| Revisión | Resultado |
|---|---|
| Nombres iguales en todos los archivos | Sir Aldric, el Guardián, Morvak, el Cristal de Luz, el santuario, F1 a F5 y estandartes 1 y 2 se usan igual en 01 a 06. |
| Orden de la estructura | Planteamiento (B1, B2) → escalada (B3) → respiro (B4) → clímax (B5) → desenlace (B6). El clímax va después de la escalada y no introduce capacidades nuevas. |
| Clases de Godot | Todas son de Godot 4.5: `Area2D`, `CharacterBody2D`, `RigidBody2D`, `Camera2D`, `CanvasLayer`, `Label`, `TextureRect`, `CPUParticles2D`, `TileMapLayer`, `Control`, `Button`, `Tween`. No se usan clases de Godot 3. |
| Disparadores y salidas | Cada transición del storyboard coincide con el disparador y la condición de salida del guion (por ejemplo, V07 → V08 solo con `nivel_completado`). |
| Final del texto y final en pantalla | El texto promete que la luz vuelve al bosque. En pantalla hoy solo cambia el altar y lo demás se cuenta en la cinemática. Es la diferencia que cubren RF-N03 y RF-N05. |
