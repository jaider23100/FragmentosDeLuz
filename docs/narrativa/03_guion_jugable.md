# 03 · Guion jugable de dos escenas

**Nivel:** Bosque Marchito. Los personajes, los objetos y los identificadores son los de `01_premisa_personajes.md` y `02_estructura_curva.md`.
**Escenas:** ESC-01 (introducción, momento clave B1) y ESC-02 (clímax y desenlace, momentos clave B5 y B6).

Todo lo que dice *Implementado* se puede comprobar en el build v1.0.0. Lo que dice *Propuesto* es para la fase de mejoras y todavía no está en el juego.

---

## ESC-01 · La llamada del Guardián

| Campo | Desarrollo del equipo |
|---|---|
| ID, nombre y ubicación | **ESC-01** · La llamada del Guardián · Lugar: pantalla de introducción (`intro.tscn`) y entrada del bosque, zona 1 (`nivel_bosque.tscn`, `Cartel1` en x = 80). |
| Propósito / momento clave | El jugador debe comprender **qué se perdió** (el Cristal), **quién lo causó** (Morvak) y **qué tiene que hacer** (recuperar 5 fragmentos). Momento clave: **B1**. |
| Disparador y precondición | Parte 1: ocurre al pulsar **Jugar** en el menú principal; no hay otra precondición. Parte 2: ocurre cuando el cuerpo de Aldric entra al área del `Cartel1` (`body_entered`), y se cumple que el cuerpo es un `Caballero`. |
| Acción del jugador | Parte 1: puede leer, pulsar **Enter** para completar el texto o pasar al siguiente, y **Esc** para saltar la intro. Parte 2: conserva todo el control. Puede leer el cartel mientras camina, salta o ataca. Controles disponibles: A/D, Espacio, J, Shift y Esc (pausa). |
| Diálogo / texto | Intro, 4 pantallas: «Durante siglos, el Cristal de Luz protegió el reino de Valdoria…», «…Morvak, el Hechicero de Sombra, robó el Cristal y lo rompió en cinco fragmentos.», «Los esparció por el bosque…», «Sir Aldric, el último guardián del santuario, juró recuperar los cinco fragmentos. Su viaje empieza ahora.». Cartel 1: «Guardián: la sombra robó el Cristal. Muévete con A/D, salta con Espacio y usa tu espada con J.». |
| Respuesta del sistema | Parte 1: el texto aparece letra por letra (40 letras/s) con el indicador «N/4 Enter: continuar Esc: saltar». Al terminar, `PantallaNarrativa.saltar()` abre `nivel_bosque.tscn`. Parte 2: `Cartel.mostrar()` pone el texto en un panel del HUD, en la parte de arriba de la pantalla, debajo del contador; `Cartel.ocultar()` lo quita al salir del área. El HUD muestra `0/5` desde el inicio. |
| Cámara / audio / efectos | Encuadre: la intro es una pantalla fija con la ilustración de Morvak y el Cristal. En el nivel, la `Camera2D` sigue a Aldric con vista lateral, limitada al rectángulo del nivel (3840 × 440). Sonido: en la intro sigue la música del menú; al entrar al nivel cambia a la música del nivel (`fase_cambiada` → JUGANDO). Alternativa visual: no hay información que dependa solo del sonido, porque toda la historia está en texto. |
| Salida / fallo / reentrada | Avanza cuando el jugador sale del área del cartel y sigue a la derecha. La escena se cierra del todo al recoger **F1** (HUD `1/5`). Si falla: en esta escena no hay fallo de historia; si un slime lo golpea, pierde 1 corazón como en el resto del nivel. Al volver: si regresa al cartel, el texto se muestra otra vez. Es un cartel de consulta, no un evento único. Si reintenta tras perder, el nivel se carga **sin** repetir la intro. |
| Estado | *Implementado.* **Propuesto:** un objetivo escrito al empezar el nivel («Recupera los 5 fragmentos del Cristal») que quede en el HUD hasta tomar F1. Hoy la meta solo se entiende por el contador `0/5` y el texto de la intro. |

---

## ESC-02 · El último fragmento

| Campo | Desarrollo del equipo |
|---|---|
| ID, nombre y ubicación | **ESC-02** · El último fragmento · Lugar: zona 5, Camino al santuario, desde el estandarte 2 (`Checkpoint2`, x = 2950) hasta el santuario (`Santuario`, x = 3780). |
| Propósito / momento clave | El jugador debe demostrar que domina lo aprendido en B2 y B3 (salto, doble salto e impulso encadenados) para tomar F5, y luego ver la consecuencia de reunir los 5 fragmentos. Momentos clave: **B5** (clímax) y **B6** (desenlace). |
| Disparador y precondición | Ocurre cuando Aldric pasa el estandarte 2 y entra a la zona 5. Se cumple que ya recorrió las zonas 1 a 4 (en la ruta principal lleva `4/5`). El cierre se dispara cuando el cuerpo de Aldric entra al área del `Santuario` y `EstadoJuego.puede_ganar()` es verdadero. |
| Acción del jugador | Puede saltar, hacer doble salto e impulso para cruzar el hueco largo, esquivar las púas y vencer o evitar al murciélago (2 golpes). Luego camina hasta el altar. Controles disponibles: A/D, Espacio (dos veces), Shift y J. No aparece ningún control nuevo. |
| Diálogo / texto | Sin diálogo durante el clímax. La información llega por señales visuales: el hueco y las púas se ven antes de saltar y el contador sube a `5/5`. En el santuario, si faltan fragmentos: «Faltan N fragmentos» (o «Falta 1 fragmento»). Cinemática final, 3 pantallas: «Sir Aldric colocó el último fragmento en el altar del santuario.», «El Cristal de Luz brilló de nuevo y su resplandor devolvió la vida al Bosque Marchito.», «Valdoria está a salvo… por ahora. En algún lugar de la sombra, Morvak sigue esperando.». |
| Respuesta del sistema | Al tomar F5: `EstadoJuego.recoger_fragmento()` suma 1 y 100 puntos; el contador del HUD late y suena `fragmento.wav`. En el santuario con 5 fragmentos: `Santuario.intentar_restaurar()` cambia el sprite al cuadro del Cristal restaurado y llama a `EstadoJuego.completar_nivel()`, que calcula el puntaje final (puntos + 100 por cada corazón) y emite `nivel_completado`. Tras 1,2 s, `NivelBosque` abre `final.tscn`; al terminarla se abre `victoria.tscn` («¡La luz ha vuelto!», puntaje y récord). |
| Cámara / audio / efectos | Encuadre: la misma cámara lateral que sigue a Aldric; el hueco y las púas quedan delante del caballero, en la dirección del avance. Sonido: `salto.wav`, `doble_salto.wav` y `dash.wav` confirman cada parte del movimiento; `dano.wav` al recibir daño. Al ganar suena `victoria.wav` y vuelve la música del menú. Alternativa visual: cada sonido tiene su equivalente en pantalla (animación del caballero, contador, corazones, cambio del altar). |
| Salida / fallo / reentrada | **Avanza si** hay 5 fragmentos y Aldric toca el santuario. **Si falla** el salto, cae al vacío, pierde 1 corazón y reaparece en el estandarte 2, al inicio de esta escena; con 0 corazones se abre «La sombra te venció» y Reintentar carga el nivel desde el inicio, sin la intro. Si llega al santuario con menos de 5, el altar no cambia, se muestra cuántos faltan y puede volver a buscarlos. **Al volver:** el cierre no se dispara dos veces, porque la variable `restaurado` del santuario lo impide. |
| Estado | *Implementado.* **Propuesto:** que el bosque recupere color con cada fragmento y que al restaurar el Cristal el nivel se ilumine antes de pasar a la cinemática. Hoy la consecuencia «devolvió la vida al bosque» solo se cuenta con texto. |

---

## Revisión cruzada

| Pregunta | ESC-01 | ESC-02 |
|---|---|---|
| ¿Qué evento la inicia? | Pulsar Jugar (intro) y `body_entered` del `Cartel1` | Pasar el estandarte 2; el cierre, `body_entered` del `Santuario` |
| ¿Qué estado permite salir? | Recoger F1 (`fragmentos == 1`) | `fragmentos == 5` y `restaurado == true` → `nivel_completado` |
| ¿Introduce una capacidad nueva? | Sí, las básicas (es el tutorial) | No: usa lo enseñado en B2 y practicado en B3 |
| ¿Nombres iguales a la ficha? | Sir Aldric, Guardián, Morvak, Cristal de Luz | Sir Aldric, Morvak, Cristal de Luz, santuario |
