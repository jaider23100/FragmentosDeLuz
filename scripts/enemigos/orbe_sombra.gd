class_name OrbeSombra
extends Area2D
## Orbe de sombra que lanza Morvak (HU-39): avanza en línea recta, quita 1 corazón al caballero y
## desaparece; la espada o el mundo también lo destruyen. Se borra solo si no choca con nada.

## Velocidad del orbe, en px/s (la fija quien lo lanza).
@export var velocidad: Vector2 = Vector2(-90.0, 0.0)
## Segundos que vive el orbe si no choca.
@export var duracion: float = 4.0
## Cambios de cuadro de la animación por segundo.
const CUADROS_POR_SEGUNDO: float = 8.0

var _tiempo: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D


func _physics_process(delta: float) -> void:
	position += velocidad * delta
	_tiempo += delta
	_sprite.frame = int(_tiempo * CUADROS_POR_SEGUNDO) % _sprite.hframes
	if _tiempo >= duracion:
		queue_free()


## Destruye el orbe (golpe de espada o choque con el mundo).
func disolver() -> void:
	queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body is Caballero:
		(body as Caballero).recibir_dano()
	disolver()


func _on_area_entered(_area: Area2D) -> void:
	# Solo detecta la capa ataque_jugador (6): es el área de la espada del caballero.
	disolver()
