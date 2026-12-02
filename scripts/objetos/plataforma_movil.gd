class_name PlataformaMovil
extends AnimatableBody2D
## Plataforma que va y vuelve en un recorrido fijo y transporta al caballero (HU-33).
##
## Es un AnimatableBody2D movido con un Tween en el paso de física, así el CharacterBody2D que está
## encima se desplaza con ella. Se puede atravesar desde abajo (colisión de un solo sentido).

## Desplazamiento desde la posición inicial hasta el otro extremo, en px.
@export var recorrido: Vector2 = Vector2(96.0, 0.0)
## Segundos que tarda en ir de un extremo al otro.
@export var duracion: float = 2.0
## Segundos que espera en cada extremo antes de volver.
@export var pausa: float = 0.5

var posicion_inicial: Vector2 = Vector2.ZERO

var _movimiento: Tween = null


func _ready() -> void:
	posicion_inicial = position
	_movimiento = create_tween().set_loops().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_movimiento.tween_property(self, "position", posicion_inicial + recorrido, duracion) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_movimiento.tween_interval(pausa)
	_movimiento.tween_property(self, "position", posicion_inicial, duracion) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_movimiento.tween_interval(pausa)
