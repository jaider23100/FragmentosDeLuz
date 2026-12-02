class_name PlataformaDerrumbe
extends StaticBody2D
## Plataforma que se derrumba (HU-38): al pisarla tiembla, cae y vuelve a su lugar al poco tiempo.
##
## Estados: FIRME → TEMBLANDO (tiempo_temblor) → CAIDA (sin colisión, tiempo_reaparecer) → FIRME.
## Un Area2D encima detecta al caballero; la colisión se apaga en diferido para no romper la física.

enum Estado { FIRME, TEMBLANDO, CAIDA }

## Segundos que tiembla antes de caer.
@export var tiempo_temblor: float = 0.5
## Segundos que tarda en volver a aparecer después de caer.
@export var tiempo_reaparecer: float = 3.0
## Desplazamiento máximo del temblor, en px.
const AMPLITUD_TEMBLOR: float = 1.0

var estado: Estado = Estado.FIRME

var _tiempo: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _forma: CollisionShape2D = $CollisionShape2D


func _physics_process(delta: float) -> void:
	if estado == Estado.FIRME:
		return
	_tiempo -= delta
	if estado == Estado.TEMBLANDO:
		_sprite.position.x = AMPLITUD_TEMBLOR * signf(sin(_tiempo * 80.0))
		if _tiempo <= 0.0:
			_caer()
	elif estado == Estado.CAIDA and _tiempo <= 0.0:
		_reaparecer()


## Empieza a temblar si está firme. Devuelve true si empezó ahora.
func pisar() -> bool:
	if estado != Estado.FIRME:
		return false
	estado = Estado.TEMBLANDO
	_tiempo = tiempo_temblor
	return true


func _caer() -> void:
	estado = Estado.CAIDA
	_tiempo = tiempo_reaparecer
	_sprite.position.x = 0.0
	_sprite.visible = false
	_forma.set_deferred("disabled", true)


func _reaparecer() -> void:
	estado = Estado.FIRME
	_sprite.visible = true
	_forma.set_deferred("disabled", false)


func _on_detector_body_entered(body: Node2D) -> void:
	if body is Caballero:
		pisar()
