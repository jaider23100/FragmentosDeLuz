# 05 · Mapa técnico en Godot 4.5 e inventario de assets

**Nivel:** Bosque Marchito. Cada viñeta de `04_storyboard.pdf` se enlaza con la escena `.tscn`, el nodo (nombre en el árbol y **clase de Godot** entre paréntesis), el evento o estado que la hace avanzar, los recursos que usa y una prueba que se puede observar.

- Los **nombres** (`Cartel1`, `Santuario`, `Hud`…) son los que eligió el equipo en el árbol de escenas.
- Las **clases** (`Area2D`, `CharacterBody2D`, `Label`…) son tipos nativos de Godot 4.5, comprobados en https://docs.godotengine.org/en/4.5/classes/.
- `Caballero`, `Cartel`, `Santuario`, `Fragmento`, `Viento`, `Roca`, `Hud` y `PantallaNarrativa` son `class_name` de scripts propios que extienden esas clases. No son tipos nuevos de Godot.
- No existe un nodo de diálogo nativo. Los textos de la historia se muestran con `Label` y la lógica está en los scripts.
- **Prueba:** `GUT` es una prueba automática de `test/unit/` (42/42 en v1.0.0). `CP` es un caso funcional manual del capítulo 6 del documento del parcial.
- **Estado:** *Existente* (en el build v1.0.0), *Validado* (existe y pasó su prueba) o *Propuesto* (todavía no existe).

## 1. Mapa viñeta → implementación

| Viñeta / escena | Archivo .tscn / nodo (clase) | Evento / estado / recurso | Prueba | Estado real | Responsable |
|---|---|---|---|---|---|
| **V01** / ESC-01 | `res://scenes/narrativa/intro.tscn` / `Intro` (`Control`, script `PantallaNarrativa`), `EtiquetaTexto` (`Label`), `Indicador` (`Label`), `Ilustracion` (`TextureRect`) | `textos` (4 cadenas, exportado en el Inspector); `indice`; un `Tween` anima `visible_ratio`; acciones `ui_accept` (Enter) y `pausa` (Esc); `escena_siguiente` = `nivel_bosque.tscn`. Recurso: `ilustracion_intro.png` | GUT `test_la_introduccion_tiene_cuatro_pantallas_y_avanza`; CP-16 | Validado | Camilo (HU-15) |
| **V02** / ESC-01 | `res://scenes/niveles/nivel_bosque.tscn` / `Cartel1` (`Area2D`, script `Cartel`) con `CollisionShape2D`; `Caballero` (`CharacterBody2D`); `Hud` (`CanvasLayer`) → `TextoCartel` (`PanelContainer`) → `EtiquetaCartel` (`Label`) | Señales `body_entered` / `body_exited` del área → `Cartel.mostrar()` / `ocultar()` → `Hud.mostrar_texto_cartel()`. El HUD se busca por el grupo `hud`. Recurso: `cartel.png` | CP-16 (los 3 carteles muestran y ocultan su texto) | Validado | Camilo (HU-15), Diego (HU-17) |
| **V03** / B2 | `nivel_bosque.tscn` / `Puas1`–`Puas3` (`Area2D`, script `Puas`); `Terreno` (`TileMapLayer`); `Caballero/Camera2D` (`Camera2D`) | `body_entered` de las púas → `EstadoJuego.recibir_dano()`. Caída: `NivelBosque._comprobar_caida()` compara `y > limite_caida_y` (520). Cámara con `limit_bottom` = 440. Recurso: `puas.png` | GUT `test_caida_ignora_invulnerabilidad_y_usa_checkpoint`; CP-05, CP-06 | Validado. **Hallazgo:** `Puas1`–`Puas3` están en y = 448, debajo de `limit_bottom` (440), y no se ven | Camilo (HU-05), Kevin |
| **V04** / B3 | `nivel_bosque.tscn` / `Viento` (`Area2D`, script `Viento`) con `CollisionShape2D` (`RectangleShape2D` 40 × 220) y `CPUParticles2D`; `Cartel3`; `Murcielago1` (`CharacterBody2D`) | `body_entered` → `Caballero.aplicar_viento(1100)`; `body_exited` → `quitar_viento()`; tope de 120 px/s | GUT `test_viento_aplica_y_quita_su_fuerza_al_caballero`; CP-10 | Validado | Kevin (HU-12) |
| **V05** / B4 | `nivel_bosque.tscn` / `Roca` (`RigidBody2D`) con `CollisionShape2D` y `AreaEmpuje` (`Area2D`); `Checkpoint2` (`Area2D`, script `Checkpoint`) | Empuje lateral con `fuerza_empuje` = 3000 (corregido en DF-06). `Checkpoint.activar()` → `EstadoJuego.activar_checkpoint()`; el sprite pasa al cuadro 1 (cian). Recursos: `roca.png`, `estandarte.png` | CP-09 (repetido con el ejecutable corregido), CP-06 | Validado | Kevin (HU-11), Camilo (HU-05) |
| **V06** / ESC-02 | `nivel_bosque.tscn` / `F5` (`Area2D`, script `Fragmento`); `Puas4`–`Puas7`; `Murcielago3`; `Caballero` (`CharacterBody2D`) | Encadenar `saltar` (dos veces) y `dash`. `Fragmento._al_recoger()` → `EstadoJuego.recoger_fragmento()` → señal `fragmentos_cambiados` → el HUD actualiza `5/5` con un pulso de escala. Recurso: `fragmento.png`, `fragmento.wav` | GUT `test_doble_salto_solo_una_vez_en_el_aire`, `test_dash_en_el_aire_solo_una_vez_por_salto`, `test_hud_se_actualiza_al_recoger_un_fragmento`; CP-02, CP-03, CP-11 | Validado | Jaider (HU-02, HU-03), Camilo (HU-13) |
| **V07** / ESC-02 | `nivel_bosque.tscn` / `Santuario` (`Area2D`, script `Santuario`) con `Sprite2D`; `Hud/Mensaje` (`Label`) | `body_entered` → `intentar_restaurar()`. Si `EstadoJuego.puede_ganar()` es falso → `Hud.mostrar_mensaje("Faltan N fragmentos")`. Si es verdadero → `restaurado = true`, `Sprite2D.frame` = 1, `EstadoJuego.completar_nivel()` → señal `nivel_completado` → `NivelBosque` espera 1,2 s y abre `final.tscn`. Recurso: `santuario.png`, `victoria.wav` | GUT `test_santuario_no_se_restaura_con_fragmentos_faltantes`, `test_santuario_completa_el_nivel_con_los_cinco_fragmentos`; CP-13 | Validado | Diego (HU-18), Camilo (HU-13) |
| **V08** / ESC-02 | `res://scenes/narrativa/final.tscn` / `Final` (`Control`, script `PantallaNarrativa`) → `escena_siguiente` = `victoria.tscn` / `Victoria` (`Control`) con `Label` y `Button` | 3 textos; al terminar, `GestorEscenas.cambiar_escena()`. La victoria muestra el puntaje con bono (`calcular_puntaje_final()`) y guarda el récord. Recursos: `ilustracion_final.png`, música del menú | GUT `test_victoria_muestra_el_puntaje_final_con_bono`; CP-13, CP-19 | Validado | Camilo (HU-15), Diego (HU-18, HU-21) |

## 2. Implementación propuesta (fase de mejoras)

Son las propuestas de `01` a `04` traducidas a nodos y eventos reales. **Ninguna está implementada todavía.**

| ID | Viñeta / escena | Archivo .tscn / nodo (clase) | Evento / estado | Prueba prevista | Estado |
|---|---|---|---|---|---|
| PN-01 | V02 / ESC-01 | `hud.tscn` / `Objetivo` nuevo (`Label`) | Visible al empezar con «Recupera los 5 fragmentos del Cristal»; se oculta con la primera emisión de `fragmentos_cambiados` (F1) | GUT nueva: el objetivo es visible con 0 fragmentos y se oculta con 1 | Propuesto |
| PN-02 | V03 | `nivel_bosque.tscn` / `Puas1`–`Puas3` (`Area2D`) | Subirlas para que el sprite quede dentro de `limit_bottom` (440), o bajar el foso | CP-05 repetido con captura: las púas se ven antes de saltar | Propuesto |
| PN-03 | V02–V07 | `nivel_bosque.tscn` / `Fondo` (`ColorRect`) y `Terreno` / `Decoracion` (`TileMapLayer`), con un `Tween` creado por script | Con cada `fragmentos_cambiados`, el color de `modulate` se acerca a uno más claro (5 pasos, de oscuro a luminoso) | GUT nueva: el brillo con 5 fragmentos es mayor que con 0; captura antes y después | Propuesto |
| PN-04 | V07 | `santuario.gd` + `hud.tscn` / `Mensaje` (`Label`) | Al tocar el santuario incompleto, el Guardián habla: «Guardián: aún faltan N fragmentos» (hoy solo dice «Faltan N fragmentos») | GUT nueva sobre `EstadoJuego.mensaje_faltantes()` o sobre el texto del santuario | Propuesto |
| PN-05 | V07 → V08 | `nivel_bosque.tscn` / `NivelBosque` (`Node2D`) | Durante los 1,2 s posteriores a `nivel_completado`, un `Tween` ilumina el nivel antes de abrir `final.tscn` | Captura del nivel iluminado; CP-13 repetido | Propuesto |
| PN-06 | V07 (desvío) | `hud.tscn` / indicador por zona (`HBoxContainer` con 5 `TextureRect`) | Marca qué fragmento (F1 a F5) falta, para que el desvío no sea a ciegas | GUT nueva: con F1 y F3 recogidos, se marcan exactamente esos dos | Propuesto |

## 3. Inventario de assets de la secuencia

Origen y licencia según `assets/LICENCIAS.md` del proyecto. Solo se listan los recursos que aparecen en las ocho viñetas.

| ID / uso | Archivo o recurso | Origen | Licencia | Estado |
|---|---|---|---|---|
| AS-01 / V01 | `res://assets/sprites/narrativa/ilustracion_intro.png` | Propio del equipo (`herramientas/arte/generar_ilustraciones.py`) | Propio | Existente |
| AS-02 / V08 | `res://assets/sprites/narrativa/ilustracion_final.png` | Propio del equipo (mismo generador) | Propio | Existente |
| AS-03 / V02–V08 | `res://assets/sprites/caballero/` (9 animaciones de Sir Aldric) | Propio del equipo (`herramientas/arte/generar_personajes.py`) | Propio | Existente |
| AS-04 / V02, V04 | `res://assets/sprites/objetos/cartel.png` | Propio del equipo | Propio | Existente |
| AS-05 / V03, V06 | `res://assets/sprites/objetos/puas.png` | Propio del equipo | Propio | Existente (en V03 no se ve: PN-02) |
| AS-06 / V05 | `res://assets/sprites/objetos/roca.png`, `estandarte.png` | Propio del equipo | Propio | Existente |
| AS-07 / V06 | `res://assets/sprites/objetos/fragmento.png` | Propio del equipo | Propio | Existente |
| AS-08 / V07 | `res://assets/sprites/objetos/santuario.png` (cuadro 0 vacío, cuadro 1 restaurado) | Propio del equipo | Propio | Existente |
| AS-09 / V02–V07 | `res://assets/sprites/tileset/tileset_bosque_marchito.png` | RottingPixels, reempaquetado por Brackeys; oscurecido por el equipo · https://brackeysgames.itch.io/brackeys-platformer-bundle | CC0 | Existente |
| AS-10 / todas | `res://assets/fuentes/PixelOperator8.ttf`, `PixelOperator8-Bold.ttf` | Jayvee Enaguas, en Brackeys Platformer Bundle | CC0 | Existente |
| AS-11 / V03, V06 | `res://assets/audio/salto.wav`, `dano.wav`, `fragmento.wav` | Brackeys y Asbjørn Thirslund, en Brackeys Platformer Bundle | CC0 | Existente |
| AS-12 / V06, V07 | `res://assets/audio/doble_salto.wav`, `dash.wav`, `checkpoint.wav`, `victoria.wav` | Propios del equipo (`herramientas/arte/generar_sonidos.py`) | Propio | Existente |
| AS-13 / V02–V07 | `res://assets/musica/musica_nivel.mp3` («Time for Adventure») | Brackeys y Sofia Thirslund, en Brackeys Platformer Bundle | CC0 | Existente |
| AS-14 / V01, V08 | `res://assets/musica/musica_menu.mp3` («[Chiptune] Medieval: The Bard's Tale») | RandomMind · https://opengameart.org/node/94347 | CC0 | Existente |
| AS-15 / PN-03, PN-05 | Ningún archivo nuevo: el cambio de luz se hace con `modulate` y `Tween` sobre los recursos existentes | — | — | Propuesto |
| AS-16 / PN-01, PN-04 | Textos nuevos del objetivo y del Guardián (cadenas en `hud.tscn` y `santuario.gd`) | Propios del equipo | Propio | Propuesto |

Todos los recursos externos son CC0 y se acreditan en la pantalla de créditos aunque la licencia no lo exija. La fase de mejoras no necesita recursos externos nuevos. Si después se agrega alguno, se registra primero en `assets/LICENCIAS.md`.
