# Ficha de rendimiento · v2.0 (HU-44)

**Historia:** HU-44 Optimización con el Profiler (issue #89) · **Responsable:** Diego · **Revisor:** Kevin
**Fecha de las mediciones:** 2026-12-02 · **Requisito:** RNF-01 (al menos 60 FPS) · **Hallazgo que responde:** G2-03

## 1. Condiciones de medición

| Dato | Valor |
|---|---|
| Equipo | Intel Core i5-13500T (13.ª gen.), gráficos integrados Intel UHD Graphics 770 |
| Motor y renderizador | Godot 4.5 estable, Compatibilidad (OpenGL 3.3), ver ADR-003 |
| **V-Sync** | **Desactivada** (`DisplayServer.VSYNC_DISABLED`) y sin límite de FPS (`Engine.max_fps = 0`) |
| Resolución | 320 × 180 escalada a la ventana (1280 × 720) |
| Ejecución | Ventana normal (no headless), un proceso de Godot por medición |
| Herramientas | `herramientas/rendimiento/medir_rendimiento.tscn` y `herramientas/rendimiento/medir_transicion.tscn` |

**Por qué V-Sync desactivada (G2-03).** Con V-Sync activa los FPS quedan topados en la frecuencia del monitor (60 Hz), así que "60 FPS" no dice si sobra o falta margen. Desactivada se ve el costo real de cada cuadro. Para RNF-01 lo que importa es que **ningún cuadro pase de 16,7 ms** (1000 / 60), por eso además del promedio se registra el **peor cuadro**.

Los scripts leen los mismos monitores del panel **Depurador › Monitores** del editor (`Performance.TIME_PROCESS`, `TIME_PHYSICS_PROCESS`, `OBJECT_NODE_COUNT`) y el tiempo de render CPU y GPU del viewport. También ponen marcas de tiempo en cada fase del bucle principal: física, proceso, antes y después de dibujar.

## 2. Escenarios

- **E1 · Sala del jefe.** Nivel 3, sala de Morvak en fase 3: tres orbes por ataque, el caso con más objetos en pantalla. Se mide durante 20 s. Se repite 3 veces.
- **E2 · Transición entre niveles.** Cambio real al nivel 3 con `GestorEscenas.cambiar_escena`, con fundido a negro. Se mide el **peor cuadro** durante la transición (el tirón que ve el jugador), la duración del fundido y los FPS de los 3 s siguientes. Se hace en arranque en frío, un proceso por medición.

## 3. Cuello de botella encontrado

| Medición (antes) | Proceso | Física | Render CPU | Render GPU |
|---|---|---|---|---|
| E1, cuadro promedio | 2,5 a 6,5 ms | 0,6 a 6,8 ms | 0,2 ms | 0,2 ms |
| E2, peor cuadro | **265 a 1.319 ms** congelado | | | |

1. **E2, la transición, era el problema real.** `GestorEscenas._cargar` usaba `change_scene_to_file`, que **carga la escena en el hilo principal**. El nivel 3 trae fondos, tileset, enemigos y Morvak. Mientras se lee del disco, el juego queda congelado con la pantalla en negro: de 265 a 271 ms con los archivos en caché del sistema y hasta 1,3 s en el primer arranque. Son entre 16 y 79 cuadros perdidos a 60 FPS.
2. **E1 tiene margen de sobra.** Más de 1.400 FPS de promedio y render por debajo de 0,3 ms; ninguna optimización ahí cambia lo que siente el jugador.
3. **Tirón aislado en E1.** El primer orbe de un arranque en frío a veces produce un cuadro de 60 a 180 ms (FPS mínimo 9,6 en E1.1). Lo investigamos con las marcas por fase: en ese cuadro el proceso, la física y el render suman menos de 3 ms; el tiempo se va fuera del código del juego (driver de OpenGL o sistema). No aparece de forma constante y desaparece después del primer arranque. Probamos precargar y dibujar el orbe antes del combate y quitar el sonido del ataque: **ninguna de las dos cosas lo eliminó**, así que no se incluyeron en el PR. Queda registrado como hallazgo abierto.

## 4. Cambio aplicado (PR `perf`)

**Carga de escenas en segundo plano.**

- `GestorEscenas.precargar(ruta)` pide la escena a `ResourceLoader.load_threaded_request`, que la carga en otro hilo.
- `cambiar_escena` pide la carga **al empezar** el fundido a negro. Así la lectura del disco ocurre mientras la pantalla se oscurece, y `_obtener_escena` espera cuadro a cuadro sin congelar el juego.
- Las pantallas de historia (`PantallaNarrativa`) piden el nivel siguiente apenas se abren. Mientras el jugador lee, el nivel ya se está cargando.
- Si la ruta no existe, se sigue volviendo al menú (CU-01 E1).
- Pruebas: `test/unit/test_carga_segundo_plano.gd` (5 pruebas). Suite completa: **92/92**.

## 5. Resultados antes y después

### E1 · Sala del jefe (control: el cambio no la toca)

| Medición | FPS prom. | FPS mín. | Proceso | Física | Render CPU | Render GPU | Nodos |
|---|---|---|---|---|---|---|---|
| Antes E1.1 | 1.402,6 | 9,6 | 6,54 ms | 6,80 ms | 0,21 ms | 0,17 ms | 194 |
| Antes E1.2 | 1.940,0 | 327,7 | 3,35 ms | 0,57 ms | 0,20 ms | 0,14 ms | 194 |
| Antes E1.3 | 1.540,3 | 322,3 | 2,50 ms | 0,53 ms | 0,21 ms | 0,16 ms | 194 |
| Después E1.1 | 1.560,6 | 9,4 | 6,13 ms | 5,85 ms | 0,19 ms | 0,15 ms | 194 |
| Después E1.2 | 2.017,6 | 333,3 | 1,68 ms | 0,58 ms | 0,19 ms | 0,13 ms | 194 |
| Después E1.3 | 2.016,0 | 431,4 | 1,48 ms | 0,64 ms | 0,19 ms | 0,13 ms | 194 |

Sin cambio significativo: era lo esperado, porque la optimización no toca el combate. La primera medición de cada tanda incluye el tirón aislado del punto 3.3 (FPS mínimo cercano a 9).

### E2 · Transición al nivel 3 (escenario optimizado)

| Medición | Peor cuadro | Duración del fundido | FPS prom. 3 s después |
|---|---|---|---|
| Antes 1 (primer arranque tras modificar archivos) | 1.318,7 ms | 1.965 ms | 1.253,3 |
| Antes 2 | 1.286,0 ms | 1.867 ms | 1.422,3 |
| Antes 3 | 271,3 ms | 617 ms | 1.959,0 |
| Antes 4 | 265,1 ms | 635 ms | 2.054,0 |
| Después 1 (primer arranque tras modificar archivos) | 100,7 ms | 820 ms | 2.006,0 |
| Después 2 | 13,1 ms | 663 ms | 1.986,3 |
| Después 3 | 13,4 ms | 665 ms | 1.998,0 |
| Después 4 | 13,0 ms | 639 ms | 2.031,0 |

**Mejora.** Con los archivos en caché, el peor cuadro de la transición bajó de unos **268 ms a unos 13 ms**, un 95 % menos. Ahora queda por debajo de 16,7 ms, así que la transición ya no pierde ningún cuadro a 60 FPS. En el arranque más frío bajó de 1,3 s a unos 0,1 s.

**Lo que no mejoró, dicho con honestidad.** La duración total del fundido es casi la misma, entre 0,6 y 0,7 s. El nivel igual tiene que cargarse; la diferencia es que ahora carga sin congelar el juego. El primer arranque después de modificar o reimportar archivos sigue teniendo un cuadro de 100 a 200 ms. Ese cuadro sale de instanciar y dibujar por primera vez en el hilo principal, que la carga en segundo plano no puede evitar. En la verificación final (2026-12-02) se repitió: 196,5 ms en la primera corrida tras reimportar, y luego 13,0, 13,0 y 16,9 ms.

## 6. Cómo repetir las mediciones

```
godot --path . res://herramientas/rendimiento/medir_rendimiento.tscn -- despues
godot --path . res://herramientas/rendimiento/medir_transicion.tscn -- despues
```

Cada línea de resultado empieza con `MEDIDA`. Para E2 se ejecuta un proceso por medición, porque la caché de recursos de Godot haría que la segunda carga dentro del mismo proceso fuera artificialmente rápida.

## 7. Evidencia del Profiler del editor

Las capturas del **Depurador › Profiler** y de **Monitores** tomadas en el editor durante E1 y E2 van en `docs/rendimiento/capturas/`.
