class_name Halo
extends Sprite2D
## Resplandor que late detrás de los objetos de luz (fragmentos, estandarte activo y Cristal restaurado).
##
## Usa mezcla aditiva (CanvasItemMaterial), así que solo aclara lo que tiene detrás. Si empieza apagado,
## [method encender] lo prende con un destello corto.

## Color del resplandor; el cian es el color de la luz en la paleta del juego (#5FF3FF).
@export var color: Color = Color(0.373, 0.953, 1.0)
## Opacidad media del resplandor.
@export_range(0.0, 1.0) var intensidad: float = 0.6
## Escala base del halo (1 = 32 x 32 px).
@export var escala_base: float = 1.0
## Cuánto crece y se achica al latir (0,1 = 10 %).
@export var amplitud_pulso: float = 0.1
## Velocidad del latido, en radianes por segundo.
@export var velocidad_pulso: float = 3.0
## true si el halo empieza prendido.
@export var encendido: bool = true

## Segundos del destello al encender.
const DURACION_DESTELLO: float = 0.4
## Cuánto más grande se ve el halo en el destello.
const ESCALA_DESTELLO: float = 2.2

var _tiempo: float = 0.0
var _factor: float = 1.0
var _destello: Tween = null


func _ready() -> void:
	_tiempo = randf() * TAU
	_factor = 1.0 if encendido else 0.0
	_aplicar()


func _process(delta: float) -> void:
	_tiempo += delta
	_aplicar()


## Prende el halo con un destello que crece y se asienta; no hace nada si ya está prendido.
func encender() -> void:
	if encendido:
		return
	encendido = true
	if _destello != null:
		_destello.kill()
	_destello = create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_destello.tween_property(self, "_factor", ESCALA_DESTELLO, DURACION_DESTELLO * 0.35)
	_destello.tween_property(self, "_factor", 1.0, DURACION_DESTELLO * 0.65)


func _aplicar() -> void:
	var latido: float = sin(_tiempo * velocidad_pulso)
	var tamano: float = escala_base * maxf(_factor, 0.0) * (1.0 + latido * amplitud_pulso)
	scale = Vector2(tamano, tamano)
	modulate = Color(color, intensidad * minf(_factor, 1.0) * (0.85 + 0.15 * latido))
	visible = _factor > 0.0
