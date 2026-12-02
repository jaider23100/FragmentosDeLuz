class_name Lampara
extends Area2D
## Lámpara de cristal de las cuevas (HU-34): al tocarla se enciende una sola vez, cuenta como un
## objetivo del nivel (EstadoJuego.recoger_fragmento) y su halo se prende.

## Cuadro del sprite con la lámpara apagada.
const CUADRO_APAGADA: int = 0
## Cuadro del sprite con la lámpara encendida.
const CUADRO_ENCENDIDA: int = 1

var encendida: bool = false

@onready var _sprite: Sprite2D = $Sprite2D
@onready var _halo: Halo = $Halo


func _ready() -> void:
	_sprite.frame = CUADRO_APAGADA


## Enciende la lámpara y suma un objetivo del nivel. Devuelve true si se encendió ahora.
func encender() -> bool:
	if encendida:
		return false
	encendida = true
	_sprite.frame = CUADRO_ENCENDIDA
	_halo.encender()
	EstadoJuego.recoger_fragmento()
	GestorAudio.reproducir_efecto("fragmento")
	return true


func _on_body_entered(body: Node2D) -> void:
	if body is Caballero:
		encender()
