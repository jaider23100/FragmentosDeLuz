# 02 · Estructura del nivel y curva de tensión

**Nivel:** Bosque Marchito, de la intro (`intro.tscn`) al cierre (`final.tscn`).
**Identificadores:** B1 a B6, iguales en la tabla, en la curva (`curva_tension.png`), en el guion (`03_guion_jugable.md`) y en el storyboard (`04_storyboard.pdf`).

El nivel recorre las cinco zonas de izquierda a derecha. Cada momento clave (B) es un cambio de situación: el jugador recibe la meta, aprende algo, enfrenta un riesgo nuevo o ve una consecuencia. **Tensión** es lo que el jugador espera que pase; **dificultad** es lo que la tarea le exige con las manos. Las dos van en escala de 1 a 5 y se miden por separado.

## Tabla de momentos clave

| Momento / acto | Qué cambia y qué hace el jugador | Tensión y motivo | Dificultad y motivo | Señal / condición de avance | Estado |
|---|---|---|---|---|---|
| **B1** / I. Planteamiento y llamada | La intro cuenta que Morvak rompió el Cristal en cinco fragmentos; Aldric aparece en la entrada del bosque (zona 1). El cartel 1 del Guardián da la meta y los controles. El jugador camina, salta, vence 2 slimes y recoge F1. | **2.** Se conoce la amenaza, pero todavía no hay peligro real. | **1.** Suelo plano y slimes que mueren de un golpe. | El HUD pasa de `0/5` a `1/5` al recoger F1. | Implementado |
| **B2** / I. Umbral | Zona 2, Barranco de espinas. Aldric salta el foso con púas y, del otro lado, el cartel 2 enseña el «salto bendecido» (doble salto) y la «embestida» (impulso). Con el doble salto sube a la cornisa de F2. Al final se toca el estandarte 1. | **3.** Primer castigo visible: las púas y el vacío quitan corazones. | **2.** El doble salto se aprende con una sola exigencia a la vez. | `2/5` en el HUD y estandarte 1 en cian: desde aquí se reaparece. | Implementado |
| **B3** / II. Pruebas y escalada | Zona 3, Claro del viento. El cartel 3 invita a entrar en la corriente. Aldric sube con el viento hasta la plataforma alta de F3 mientras un murciélago (2 golpes) lo hostiga. | **4.** El enemigo vuela y se mezcla con el control en el aire. | **3.** Hay que combinar viento, doble salto y espada. | `3/5` en el HUD. | Implementado |
| **B4** / II. Respiro y preparación | Zona 4, Ruinas de piedra. No hay prisa: el jugador observa la cornisa alta, empuja la roca debajo y la usa de escalón para llegar a F4. Al final toca el estandarte 2, justo antes del tramo más difícil. | **3.** Baja: es un problema de pensar, no de reflejos. El conflicto sigue (1 slime y 1 murciélago). | **3.** Se mantiene: hay enemigos, pero el reto principal es entender la roca. | `4/5` en el HUD y estandarte 2 en cian. | Implementado |
| **B5** / III. Clímax | Zona 5, Camino al santuario. Hueco largo con púas y un murciélago. Para cruzarlo y tomar F5 hay que encadenar salto, doble salto e impulso, lo aprendido en B2. No aparece ninguna mecánica nueva. | **5.** Último fragmento; un error cuesta un corazón y obliga a volver al estandarte 2. | **5.** Es el movimiento de máximo alcance del juego. | `5/5` en el HUD. | Implementado |
| **B6** / III. Desenlace | Aldric llega al santuario con los 5 fragmentos. El altar muestra el Cristal restaurado y empieza la cinemática final: el bosque recupera la vida, pero Morvak sigue en la sombra. Luego, la pantalla «¡La luz ha vuelto!» con el puntaje. | **2.** La meta se cumple; queda un aviso sobre Morvak. | **1.** Solo hay que llegar y leer. | `EstadoJuego.completar_nivel()` emite `nivel_completado`; se abre `final.tscn` y después `victoria.tscn`. | Implementado |

## Bifurcación y reintento

- **Santuario con menos de 5 fragmentos (desvío desde B6):** el altar no se activa y el HUD muestra «Faltan N fragmentos». El jugador vuelve atrás a buscar lo que le falta y regresa al santuario. La ruta se reúne otra vez en B6. *Implementado.*
- **Caída al vacío (B2 a B5):** pierde 1 corazón y reaparece en el último estandarte tocado, o en el inicio si no tocó ninguno. *Implementado.*
- **Sin corazones:** pantalla «La sombra te venció». El botón Reintentar carga directo el nivel, **sin repetir la intro**, como pide el taller. *Implementado.*
- **Propuesto:** mostrar en el HUD qué fragmentos faltan, por zona, para que el desvío desde B6 no dependa de recorrer el nivel a ciegas.

## Curva de tensión y dificultad

![Curva de tensión y dificultad por momento clave](curva_tension.png)

**Ascenso justificado (B2 → B3):** la tensión sube de 3 a 4 porque aparece el primer enemigo volador justo cuando el jugador depende del viento y no controla del todo su altura.

**Descenso justificado (B3 → B4):** la tensión baja de 4 a 3 aunque la dificultad se mantiene en 3. La zona 4 cambia la exigencia de reflejos por observación: el jugador mira la cornisa, entiende la roca y toca el estandarte 2. Así llega a B5 con un punto de reaparición cerca y con la cabeza despejada.

**Relación con el clímax:** B5 solo pide lo que se enseñó en B2 (doble salto e impulso) y se practicó en B3 (control en el aire). Si se cambia el orden de B2 y B5, el clímax exigiría algo que el jugador todavía no aprendió. Por eso el orden no se puede intercambiar.

Los valores de tensión son una intención de diseño del equipo y todavía no están validados. Las 4 sesiones reales de prueba de juego del parcial midieron usabilidad (SUS), no tensión. Habrá que contrastarlos con jugadores después de las mejoras. La dificultad sí coincide con la curva de dificultad por zona del documento del parcial (sección 2.5.2).
