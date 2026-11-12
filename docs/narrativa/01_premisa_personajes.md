# 01 · Premisa y ficha de personajes

**Juego:** Fragmentos de Luz (Godot 4.5, versión 1.0.0)
**Nivel elegido:** Bosque Marchito (`res://scenes/niveles/nivel_bosque.tscn`), con su introducción (`res://scenes/narrativa/intro.tscn`) y su cierre (`res://scenes/narrativa/final.tscn`).

Convención de estado usada en todos los archivos de esta carpeta:

- **Implementado:** existe en el build v1.0.0 y se puede ver jugando.
- **Propuesto:** idea para este nivel que todavía no está en el build.

## Logline

Cuando Morvak, el Hechicero de Sombra, rompe el Cristal de Luz en cinco fragmentos y los esparce por el bosque, Sir Aldric, el último guardián del santuario, debe recuperarlos pese a las criaturas convertidas en sombra y a los abismos del camino, para evitar que el Bosque Marchito y el reino de Valdoria queden para siempre sin luz.

## Ficha

| Campo | Desarrollo del equipo |
|---|---|
| Nombre del juego y nivel elegido | Fragmentos de Luz · Bosque Marchito (único nivel, cinco zonas de 768 px de ancho). |
| Logline | La de arriba. |
| Protagonista / rol controlado | **Sir Aldric**, caballero guardián del santuario (`Caballero`, `CharacterBody2D`, grupo `jugador`). Capacidades: correr, saltar, doble salto («salto bendecido»), impulso con escudo («embestida») y golpe de espada. Límites: 3 corazones; no puede volar ni atacar a distancia; si cae al vacío pierde un corazón. |
| Objetivo verificable | Se considera alcanzado cuando el sistema registra 5 fragmentos (`EstadoJuego.fragmentos == 5`) y Aldric toca el santuario: el altar cambia al cuadro del Cristal restaurado y se emite `nivel_completado`. |
| Motivación / cambio esperado | Desea cumplir el juramento de guardián y devolver la luz al bosque (texto 4 de la intro). No hay arco interno: es un nivel corto de 5 a 8 minutos y el cambio se muestra en el mundo, no en el personaje. El final deja a Valdoria «a salvo… por ahora». |
| Conflicto y obstáculo | Se opone **Morvak**, que robó el Cristal y lo rompió. No aparece en el nivel: actúa a través de sus consecuencias, que son las criaturas vueltas sombra (4 slimes y 3 murciélagos), el bosque marchito y los fragmentos dispersos en sitios difíciles. El jugador lo enfrenta con la espada (slime 1 golpe, murciélago 2), con el movimiento (doble salto, impulso), con la corriente de viento y con la roca que sirve de escalón. |
| Lo que está en juego | Si no reúne los cinco fragmentos, el Cristal no se restaura y el bosque sigue sin luz. Se comunica así: el santuario no se activa y muestra «Faltan N fragmentos»; si se pierden los 3 corazones aparece «La sombra te venció». |
| Aliado o personaje secundario | **El Guardián del bosque**, una voz que habla por el cartel 1 («Guardián: la sombra robó el Cristal…»). Aporta la meta y los controles básicos. Los carteles 2 y 3 enseñan el doble salto, el impulso y el viento; no resuelven nada por el jugador. |
| Tono | Dos rasgos: **melancólico** (bosque apagado) y **esperanzador** (la luz se recupera de a poco). Decisión visual: el tileset está oscurecido y, sobre ese fondo, el estandarte pasa de gris a cian al activarse y el altar del santuario muestra el Cristal restaurado al ganar. Decisión sonora: la música del nivel acompaña el recorrido; al recoger un fragmento suena `fragmento.wav` y al ganar, `victoria.wav`. |
| Acciones y límites del alcance | Verbos del jugador: moverse, saltar, doble salto, impulso, atacar, empujar la roca, recoger y activar estandartes. No se incluye: combate contra Morvak (no hay jefe final), diálogos ramificados, inventario ni segundo nivel. |
| Estado del prototipo | **Ya existe:** intro de 4 textos, 3 carteles, 5 fragmentos con contador `0/5` en el HUD, santuario con mensaje de faltantes, 2 estandartes de reaparición, cinemática final de 3 textos, pantallas de victoria y derrota. **Propuesto para este nivel:** que el bosque recupere color a medida que se recogen fragmentos; un objetivo escrito en pantalla al empezar («Recupera los 5 fragmentos»); que el Guardián confirme en el santuario cuántos fragmentos faltan con su propia voz. |
| Comprobación en pantalla | El objetivo se entiende al ver el contador `0/5` del HUD y el cartel 1. Su consecuencia se ve en el santuario: el altar vacío pasa al Cristal restaurado y luego aparece la cinemática final. |

## Revisión de las tres relaciones (sección 2.4 del taller)

| Relación | ¿Existe en el build? | Evidencia o lo que falta |
|---|---|---|
| Objetivo → acción | Sí | Recoger fragmentos suma al contador (`Fragmento._al_recoger()` → `EstadoJuego.recoger_fragmento()`). Cada fragmento exige la mecánica de su zona (F2 doble salto, F3 viento, F4 roca, F5 combinación). |
| Obstáculo → regla | Sí | Los enemigos quitan 1 corazón (`EstadoJuego.recibir_dano()`), el vacío también (`NivelBosque._comprobar_caida()`) y el santuario no acepta menos de 5 fragmentos (`EstadoJuego.puede_ganar()`). |
| Consecuencia → señal | En parte | El santuario cambia de cuadro y se muestra el final. **Falta:** que el bosque cambie de verdad dentro del nivel. Hoy la recuperación de la luz solo se cuenta con texto en `final.tscn`. Queda como propuesta. |
