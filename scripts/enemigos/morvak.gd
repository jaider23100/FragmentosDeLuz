class_name Morvak
extends Enemigo
## Morvak, el jefe final de la Torre (HU-40). Extiende [Enemigo], así la espada del caballero lo golpea
## igual que a los demás enemigos.
##
## Máquina de estados: ESPERA (hasta que el caballero entra en la sala) → FLOTANDO (va y viene) →
## ATACANDO (lanza orbes) → VULNERABLE (solo aquí recibe daño) → HERIDO → FLOTANDO … → VENCIDO.
## Tiene 3 fases: cada tercio de vida perdido lo vuelve más rápido y lanza un orbe más.
## Al vencerlo cuenta como el objetivo del nivel y lo completa.

signal combate_iniciado
signal vida_cambiada(vida: int, maxima: int)
signal fase_cambiada(fase: int)
signal vencido

enum Estado { ESPERA, FLOTANDO, ATACANDO, VULNERABLE, HERIDO, VENCIDO }

const ORBE: PackedScene = preload("res://scenes/enemigos/orbe_sombra.tscn")
## Cuadros del sprite: 0 y 1 flotando, 2 atacando, 3 vulnerable.
const CUADRO_ATAQUE: int = 2
const CUADRO_VULNERABLE: int = 3
const FASES: int = 3

## Distancia a la que se activa el combate, en px.
@export var rango_activacion: float = 140.0
## Distancia horizontal que recorre a cada lado de su punto inicial, en px.
@export var amplitud_vuelo: float = 70.0
## Segundos flotando entre un ataque y otro en la fase 1 (se reduce en cada fase).
@export var tiempo_entre_ataques: float = 2.4
## Segundos vulnerable en la fase 1 (se reduce en cada fase).
@export var tiempo_vulnerable: float = 2.0
## Velocidad de los orbes en la fase 1, en px/s (aumenta en cada fase).
@export var velocidad_orbe: float = 80.0

var estado: Estado = Estado.ESPERA
var fase: int = 1

var _tiempo: float = 0.0
var _origen: Vector2 = Vector2.ZERO
var _angulo_vuelo: float = 0.0

@onready var _sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	super()
	_origen = position
	add_to_group("jefe")


## Empieza el combate (lo llama la detección o el nivel). Solo ocurre una vez.
func iniciar_combate() -> void:
	if estado != Estado.ESPERA:
		return
	_cambiar(Estado.FLOTANDO, _duracion_vuelo())
	combate_iniciado.emit()
	vida_cambiada.emit(vida, vida_maxima)


## Lanza tantos orbes como la fase actual, abiertos en abanico hacia [param objetivo].
## Devuelve los orbes creados.
func atacar(objetivo: Vector2) -> Array[OrbeSombra]:
	var creados: Array[OrbeSombra] = []
	var direccion: Vector2 = (objetivo - global_position).normalized()
	if direccion == Vector2.ZERO:
		direccion = Vector2.LEFT
	for i: int in fase:
		var abanico: float = (i - (fase - 1) / 2.0) * 0.35
		var orbe: OrbeSombra = ORBE.instantiate()
		orbe.velocidad = direccion.rotated(abanico) * (velocidad_orbe + (fase - 1) * 20.0)
		orbe.position = position + Vector2(0, -24)
		if get_parent() != null:
			get_parent().add_child(orbe)
		creados.append(orbe)
	GestorAudio.reproducir_efecto("dash")
	return creados


## Solo recibe daño cuando está vulnerable (RN-05 adaptada al jefe).
func recibir_golpe() -> void:
	if estado != Estado.VULNERABLE:
		return
	super()


## Vencido: cuenta como el objetivo del nivel, suma los puntos y completa el nivel.
func morir() -> void:
	_cambiar(Estado.VENCIDO, 0.0)
	_caballero_en_contacto = null
	$AreaDano.set_deferred("monitoring", false)
	EstadoJuego.registrar_enemigo_derrotado()
	EstadoJuego.recoger_fragmento()
	vida_cambiada.emit(0, vida_maxima)
	vencido.emit()
	var desvanecer: Tween = create_tween()
	desvanecer.tween_property(self, "modulate:a", 0.0, 1.0)
	EstadoJuego.completar_nivel()


func _al_recibir_golpe() -> void:
	vida_cambiada.emit(vida, vida_maxima)
	var nueva_fase: int = clampi(FASES - ceili(float(vida) / float(vida_maxima) * FASES) + 1, 1, FASES)
	if nueva_fase != fase:
		fase = nueva_fase
		fase_cambiada.emit(fase)
	_cambiar(Estado.HERIDO, 0.4)


func _mover(delta: float) -> void:
	match estado:
		Estado.ESPERA:
			var caballero: Node2D = get_tree().get_first_node_in_group("jugador") as Node2D
			if caballero != null and global_position.distance_to(caballero.global_position) <= rango_activacion:
				iniciar_combate()
			return
		Estado.VENCIDO:
			return
		Estado.FLOTANDO:
			_angulo_vuelo += delta * (1.2 + 0.4 * (fase - 1))
			position.x = _origen.x + sin(_angulo_vuelo) * amplitud_vuelo
			position.y = _origen.y + sin(_angulo_vuelo * 2.0) * 6.0
	_tiempo -= delta
	if _tiempo > 0.0:
		return
	match estado:
		Estado.FLOTANDO:
			_cambiar(Estado.ATACANDO, 0.5)
			var caballero: Node2D = get_tree().get_first_node_in_group("jugador") as Node2D
			atacar(caballero.global_position if caballero != null else global_position + Vector2.LEFT)
		Estado.ATACANDO:
			_cambiar(Estado.VULNERABLE, tiempo_vulnerable - 0.3 * (fase - 1))
		Estado.VULNERABLE, Estado.HERIDO:
			_cambiar(Estado.FLOTANDO, _duracion_vuelo())


func _duracion_vuelo() -> float:
	return tiempo_entre_ataques - 0.5 * (fase - 1)


func _cambiar(nuevo: Estado, duracion: float) -> void:
	estado = nuevo
	_tiempo = duracion
	_sprite.frame = CUADRO_ATAQUE if nuevo == Estado.ATACANDO else (CUADRO_VULNERABLE if nuevo == Estado.VULNERABLE else 0)
	_sprite.modulate = Color(1.6, 1.6, 1.6) if nuevo == Estado.HERIDO else Color.WHITE
