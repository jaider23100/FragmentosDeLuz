# ADR-007: Buses de audio Master, Musica y SFX con volumen en decibelios

- **Fecha:** 1 de diciembre de 2026
- **Estado:** Aceptada
- **Historia:** HU-27 (PR #61)

## Contexto

La versión 1.0.0 tenía los buses `Musica` y `Efectos`. La guía del parcial final exige los buses **Master, Musica y SFX**, con Musica y SFX enviando a Master, y controles deslizantes de volumen que actúen sobre los buses con `AudioServer.set_bus_volume_db()` y `linear_to_db()`. El control deslizante da un valor lineal de 0 a 1, pero el bus trabaja en decibelios. Pasar el valor lineal directamente haría que el volumen cambie casi nada en la mayor parte del recorrido del control y de golpe al final.

## Decisión

- En `default_bus_layout.tres` el bus `Efectos` pasa a llamarse **`SFX`**. `Musica` y `SFX` envían a `Master`.
- `GestorAudio` reproduce la música por `Musica` y los efectos por `SFX`, en 6 canales `AudioStreamPlayer` con `bus = &"SFX"`.
- `GestorAudio.aplicar_volumen(bus, valor)` convierte con `linear_to_db(valor)` y silencia el bus con `set_bus_mute` cuando el valor es 0, porque `linear_to_db(0)` es infinito negativo. `obtener_volumen()` hace el camino inverso con `db_to_linear()`.
- El panel de Opciones usa esas dos funciones, y el volumen se guarda en `partida.cfg` (ADR-005).

## Consecuencias

- **Positivas:** cumple la guía. El volumen se percibe proporcional al control. Los nombres de los buses coinciden en el editor, el código, el documento y las pruebas (`test_audio.gd` comprueba los buses, el envío a Master y que 0,5 lineal se aplique como `linear_to_db(0,5)`, unos −6 dB).
- **Negativas:** el cambio de nombre obliga a actualizar todas las referencias a `"Efectos"` y los documentos que lo nombraban. En la interfaz el control se sigue llamando «Efectos» porque es el texto que ve el jugador.

## Alternativas descartadas

1. **Mantener el nombre `Efectos`:** funciona, pero no coincide con el esquema que pide la guía y obliga a explicar la diferencia en cada revisión.
2. **Ajustar el volumen de cada `AudioStreamPlayer` (`volume_db`) en vez del bus:** habría que recorrer todos los reproductores, y un efecto nuevo podría quedar sin ajustar.
3. **Escalar el valor del control a decibelios con una regla lineal propia:** reinventa `linear_to_db()` y no maneja bien el valor 0.
