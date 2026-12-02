# ADR-006: Gestión de niveles con una clase base, una lista de niveles y datos por nivel

- **Fecha:** 1 de diciembre de 2026
- **Estado:** Aceptada
- **Historias:** HU-32 (PR #74), HU-35 (PR #78), HU-36 (PR #79)

## Contexto

La versión 1.0.0 tenía un solo nivel. `NivelBosque` concentraba la caída al vacío, la reaparición, la derrota y la victoria, y `GestorEscenas` tenía rutas fijas (`NIVEL`, `FINAL`). La versión 2.0.0 necesita tres niveles con progresión, un puntaje que se acumule entre niveles, historia entre un nivel y otro, y niveles que se puedan regenerar sin escribirlos a mano en el editor.

## Decisión

- **Clase base `Nivel`** (`scripts/niveles/nivel.gd`): reúne la lógica común (caída, reaparición, derrota, oscuridad que se aclara y paso al nivel siguiente). Cada nivel solo la extiende (`NivelBosque`, `NivelCuevas`) y configura en el Inspector `total_objetivos`, `nombre_objetivo`, `color_oscuridad` y `limites_camara`.
- **`EstadoJuego`** separa la partida nueva (`reiniciar()`) de empezar o reintentar un nivel (`iniciar_nivel()`). El puntaje final de cada nivel queda en `puntos_campana`, y así al reintentar solo se pierden los puntos del nivel en curso (RN-13).
- **`GestorEscenas`** guarda la lista `niveles` y el `nivel_actual`. `completar_nivel_actual()` desbloquea y guarda el siguiente nivel, y `destino_tras_nivel()` decide qué viene después: la pantalla de historia de `narrativas_previas` si existe, el siguiente nivel o, tras el último, el final.
- **Generador con datos por nivel:** `herramientas/nivel/construir_nivel.gd` lee un archivo de datos (`datos_bosque.gd`, `datos_cuevas.gd`) con el terreno, las instancias, las monedas, los textos de los carteles y las propiedades del nivel, y guarda una escena `.tscn` por nivel.

## Consecuencias

- **Positivas:** agregar un nivel es escribir un archivo de datos, agregarlo a `niveles` y, si hace falta, su pantalla de historia. La lógica no se duplica. El nivel 1 regenerado quedó idéntico al de la versión 1.0.0, comprobado al comparar la escena. La progresión se prueba sin cargar escenas (`test_progresion.gd`).
- **Negativas:** las escenas de los niveles son generadas, así que un cambio hecho a mano en el editor se pierde al regenerar; los cambios deben ir en el archivo de datos. `GestorEscenas` ahora tiene estado (`nivel_actual`), y las pruebas que lo modifican deben restaurarlo.

## Alternativas descartadas

1. **Una escena por nivel hecha a mano en el editor:** cambios difíciles de revisar en un PR, porque el `.tscn` crece mucho, y riesgo de que los niveles diverjan en lo común.
2. **Un solo nivel enorme con zonas por nivel:** no permite seleccionar ni continuar desde un nivel, y vuelve lento cargar el juego.
3. **Copiar `nivel_bosque.gd` para cada nivel:** duplica la lógica de caída, derrota y victoria; un arreglo tendría que hacerse tres veces.
