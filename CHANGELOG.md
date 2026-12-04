# Registro de cambios

Todos los cambios relevantes del proyecto se documentan en este archivo.

El formato sigue [Keep a Changelog](https://keepachangelog.com/es-ES/1.1.0/) y el proyecto usa [versionado semántico](https://semver.org/lang/es/).

## [Sin publicar]

## [2.0.0] - 2026-12-04

### Añadido
- Plataformas que se derrumban: tiemblan al pisarlas, caen y vuelven a su lugar a los 3 s (HU-38).
- Orbe de sombra: proyectil que quita 1 corazón y se destruye con la espada o al chocar (HU-39).
- Morvak, el jefe final, con 3 fases cada vez más rápidas; solo recibe daño cuando queda vulnerable (HU-40).
- Nivel 3 · Torre de Morvak: ascenso vertical con losas que caen, viento, plataforma vertical y la sala del jefe (HU-41).
- Historia de la subida a la torre y final verdadero al vencer a Morvak (HU-42).
- Barra de vida del jefe en el HUD (HU-43).

### Cambiado
- Las escenas se cargan en segundo plano durante el fundido y, desde las pantallas de historia, mientras se lee: el peor cuadro de la transición al nivel 3 baja de unos 268 ms a unos 13 ms con V-Sync desactivada (HU-44).

### Corregido
- Nivel 1: del foso con púas del barranco ya se sale con un salto simple, y el cartel que enseña el doble salto está antes del foso (HU-45, hallazgo PT-01 de la ronda 1).
- Nivel 2: hay un checkpoint antes del abismo y la segunda plataforma móvil deja la galería al alcance de un salto simple (HU-46, hallazgo PT-02 de la ronda 1).

## [1.2.0] - 2026-12-02

### Añadido
- Estructura de varios niveles: clase base `Nivel`, progresión con desbloqueo guardado y puntaje acumulado de la campaña (HU-32).
- Plataformas móviles (`AnimatableBody2D`) que transportan al caballero (HU-33).
- Lámparas de cristal: cuentan como objetivo del nivel y la cueva se aclara con cada una (HU-34).
- Nivel 2 · Cuevas de Valdoria con 3 lámparas, plataformas móviles, viento, enemigos y una salida que solo abre con las 3 lámparas (HU-35).
- Pantalla de historia entre el nivel 1 y el 2 (HU-36).
- Botones Continuar y Seleccionar nivel en el menú principal, con los niveles desbloqueados (HU-37).

### Cambiado
- Al terminar el nivel 1 ya no aparece el final: la historia continúa hacia las cuevas. El final se muestra después del último nivel.
- El generador de niveles lee un archivo de datos por nivel; el nivel 1 no cambia.

## [1.1.0] - 2026-12-01

### Añadido
- Fundido a negro de 0,25 s entre pantallas; un segundo clic durante el fundido no abre otra pantalla (HU-24).
- Tiempo de coyote de 0,1 s y búfer de salto de 0,12 s (HU-25).
- Fondo del bosque con paralaje en tres capas de arte propio (HU-26).
- Halo de luz que late en los fragmentos y se enciende en el estandarte y en el altar (HU-28).
- Sacudida de cámara al perder un corazón y humo de sombra al vencer un enemigo (HU-29).
- Guardado en `user://partida.cfg` con el nivel desbloqueado y las cinco mejores puntuaciones; migra el `config.cfg` de la versión 1.0.0 sin borrarlo (HU-30).
- Pantalla de tabla de puntuaciones desde el menú principal (HU-31).

### Cambiado
- El bus de audio `Efectos` pasa a llamarse `SFX`; los buses `Musica` y `SFX` envían a `Master` (HU-27).
- El mejor puntaje del menú es ahora el primero de la tabla de puntuaciones.

## [1.0.0] - 2026-10-23

### Añadido
- Guardado del mejor puntaje y del volumen en `user://config.cfg` con el autoload GestorGuardado; tolera archivos ausentes o dañados (HU-21).
- El menú principal muestra el mejor puntaje y la victoria avisa "¡Nuevo mejor puntaje!" (RN-09).
- Pantalla de créditos con el equipo, los recursos de terceros, sus licencias y el aviso de Godot (HU-22).
- Ejecutable de Windows que funciona sin instalar Godot (HU-23).

### Cambiado
- El volumen inicial se toma de la configuración guardada y se guarda al presionar Volver en Opciones.

## [0.2.0] - 2026-10-22

### Añadido
- Ataque con espada, daño con retroceso, invulnerabilidad con parpadeo y sprites propios del caballero (HU-08, HU-09).
- Murciélago perseguidor con máquina de estados (HU-10) y slime con sprite animado.
- Roca empujable (RigidBody2D), corriente de viento (Area2D) y púas (HU-11, HU-12).
- Fragmentos del Cristal y monedas coleccionables (HU-13, HU-14).
- Introducción, carteles de piedra, santuario y cinemática final (HU-15).
- Música del menú y del nivel, y efectos de sonido de las acciones principales con GestorAudio (HU-16).
- HUD con corazones, fragmentos y puntaje, y menú de pausa (HU-17, HU-19).
- Pantallas de victoria y derrota (HU-18) y panel de opciones con volumen de música y efectos (HU-20).
- Nivel completo del Bosque Marchito con el tileset oscurecido y herramientas que generan el arte propio.

### Cambiado
- La colisión del caballero pasa a 10x20 para el sprite de 24x24.
- "Jugar" abre la introducción antes del nivel.

### Corregido
- La roca no se movía al empujarla: la fuerza de empuje ahora supera la fricción con el suelo (DF-06).
- Esc o Enter en la introducción ya no deja error en el depurador (DF-05).

## [0.1.0] - 2026-10-20

### Añadido
- Estructura inicial del proyecto Godot 4.5 (renderizador Compatibility, resolución base 320×180, filtro Nearest).
- Input Map con las acciones `mover_izquierda`, `mover_derecha`, `saltar`, `dash`, `atacar` y `pausa`.
- Nombres de las 8 capas de colisión 2D y buses de audio `Musica` y `Efectos`.
- Caballero con movimiento, salto, doble salto y dash (HU-01, HU-02, HU-03).
- Slime patrullero (HU-04), checkpoints y caída al vacío en el nivel en greybox (HU-05).
- Menú principal y gestor de escenas (HU-06).
- GUT 9.5.0, autoload EstadoJuego con las reglas de negocio y pruebas automatizadas (HU-07).
