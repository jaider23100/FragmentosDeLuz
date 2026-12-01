class_name CamaraSacudida
extends Camera2D
## Cámara del caballero con sacudida por «trauma» (HU-29): cada daño suma trauma y este decae solo.
##
## El desplazamiento usa el cuadrado del trauma, así un golpe se siente fuerte al principio y se
## apaga suave. Escucha [signal EstadoJuego.corazones_cambiados]: solo sacude cuando los corazones bajan.

## Trauma que suma cada corazón perdido (0 a 1).
@export var trauma_por_dano: float = 0.6
## Trauma que se pierde por segundo.
@export var decaimiento: float = 1.8
## Desplazamiento máximo de la cámara con trauma 1, en px (la vista mide 320 × 180).
@export var desplazamiento_maximo: Vector2 = Vector2(6.0, 4.0)

var trauma: float = 0.0

var _corazones_previos: int = EstadoJuego.MAX_CORAZONES


func _ready() -> void:
	_corazones_previos = EstadoJuego.corazones
	EstadoJuego.corazones_cambiados.connect(_on_corazones_cambiados)


func _process(delta: float) -> void:
	if trauma <= 0.0:
		offset = Vector2.ZERO
		return
	trauma = maxf(trauma - decaimiento * delta, 0.0)
	var fuerza: float = trauma * trauma
	offset = Vector2(randf_range(-1.0, 1.0) * desplazamiento_maximo.x * fuerza,
		randf_range(-1.0, 1.0) * desplazamiento_maximo.y * fuerza).round()


## Suma [param cantidad] de trauma, con un máximo de 1.
func agregar_trauma(cantidad: float) -> void:
	trauma = minf(trauma + cantidad, 1.0)


func _on_corazones_cambiados(corazones: int) -> void:
	if corazones < _corazones_previos:
		agregar_trauma(trauma_por_dano)
	_corazones_previos = corazones
