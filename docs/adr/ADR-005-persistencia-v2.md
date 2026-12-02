# ADR-005: Persistencia v2 en `user://partida.cfg` con migración desde la versión 1

- **Fecha:** 1 de diciembre de 2026
- **Estado:** Aceptada. Reemplaza a ADR-002.
- **Historia:** HU-30 (PR #64)

## Contexto

En la versión 2.0.0 el juego tiene tres niveles, así que debe guardar el progreso (el nivel desbloqueado), la tabla local de las cinco mejores puntuaciones y el volumen de los buses de audio. La guía del parcial final pide guardarlo en `user://` con ConfigFile o JSON, con control de versión del formato, y que el juego arranque sin errores si el archivo no existe o está dañado (RNF-08). Además, los jugadores de la versión 1.0.0 ya tienen un `user://config.cfg` con su récord y su volumen, y no deben perderlos.

## Decisión

Se sigue usando `ConfigFile` (como en ADR-002), con estos cambios:

- El archivo pasa a ser `user://partida.cfg`, con `meta/version = 2` y las secciones `progreso` (`nivel_desbloqueado`), `puntuaciones` (`mejores`, un arreglo de enteros) y `audio` (`volumen_musica` y `volumen_efectos`, de 0 a 1).
- `GestorGuardado.cargar()` acepta los formatos 2 y 1. Una versión desconocida o un archivo dañado dejan los valores por defecto.
- Si no existe `partida.cfg` pero sí el `config.cfg` de la versión 1.0.0, se migra: el récord pasa a la tabla, se conserva el volumen y se escribe `partida.cfg`. El archivo viejo no se borra.
- `mejor_puntaje` deja de guardarse aparte: es el primer elemento de la tabla (RN-09). La tabla guarda como máximo cinco puntajes, ordenados de mayor a menor (RN-11).
- `desbloquear_nivel()` nunca retrocede ni pasa de 3 (RN-12).

## Consecuencias

- **Positivas:** nadie pierde su récord al actualizar. El formato sigue siendo legible y editable para depurar. Las pruebas (`test_gestor_guardado.gd`) cubren archivo ausente, dañado, versión desconocida, migración, tabla y desbloqueo usando archivos de prueba, sin tocar el guardado real.
- **Negativas:** el código mantiene la lectura del formato 1 mientras haya archivos viejos. Las pruebas tienen que cambiar `ruta` y `ruta_anterior` para no tocar el guardado real.

## Alternativas descartadas

1. **Seguir en `config.cfg` cambiando solo `meta/version`:** obliga a mezclar dos esquemas en el mismo archivo, y el nombre ya no describe el contenido (ahora es una partida, no solo una configuración).
2. **JSON:** pierde los tipos enteros y exige más validación (ADR-002 ya lo descartó por eso).
3. **No migrar:** es más simple, pero los jugadores de la versión 1.0.0 perderían su récord y su volumen.
