class_name Nivel
extends Node2D
## Base de todos los niveles (HU-32): inicia el nivel en EstadoJuego, controla la caída al vacío,
## la reaparición, la derrota y el paso al nivel siguiente.
##
## Cada nivel es una escena cuyo nodo raíz usa un script que extiende esta clase y configura en el
## Inspector cuántos objetivos pide y cómo se llaman.

## Segundos de espera antes de cambiar a la pantalla de derrota o a la escena siguiente.
const PAUSA_ANTES_DE_PANTALLA: float = 1.2

## Objetivos que hay que reunir para ganar el nivel (RN-06).
@export var total_objetivos: int = 5
## Nombre en singular del objetivo, para el HUD y los mensajes («fragmento», «lámpara»).
@export var nombre_objetivo: String = "fragmento"
## Coordenada Y a partir de la cual el caballero cayó al vacío, en px.
@export var limite_caida_y: float = 520.0
## Zona visible del nivel; la cámara del caballero no sale de este rectángulo, en px.
@export var limites_camara: Rect2i = Rect2i(0, 0, 3840, 440)
## Color del nivel sin ningún objetivo reunido; blanco = sin oscuridad. Con otro color se agrega un
## CanvasModulate que se aclara un paso con cada objetivo, hasta el blanco con todos (HU-34).
@export var color_oscuridad: Color = Color.WHITE
## Segundos que tarda la cueva en aclararse un paso.
const DURACION_ACLARAR: float = 0.8

var posicion_inicio: Vector2 = Vector2.ZERO

var _oscuridad: CanvasModulate = null

@onready var _caballero: Caballero = $Caballero
@onready var _marcador_inicio: Marker2D = $PosicionInicio
@onready var _camara: Camera2D = $Caballero/Camera2D


func _ready() -> void:
	posicion_inicio = _marcador_inicio.global_position
	_camara.limit_left = limites_camara.position.x
	_camara.limit_top = limites_camara.position.y
	_camara.limit_right = limites_camara.end.x
	_camara.limit_bottom = limites_camara.end.y
	EstadoJuego.iniciar_nivel(total_objetivos, nombre_objetivo)
	if color_oscuridad != Color.WHITE:
		_oscuridad = CanvasModulate.new()
		_oscuridad.name = "Oscuridad"
		_oscuridad.color = color_oscuridad
		add_child(_oscuridad)
		EstadoJuego.fragmentos_cambiados.connect(_on_objetivos_cambiados)
	EstadoJuego.cambiar_fase(EstadoJuego.Fase.JUGANDO)
	EstadoJuego.jugador_murio.connect(_on_jugador_murio)
	EstadoJuego.nivel_completado.connect(_on_nivel_completado)
	_caballero.reaparecer(posicion_inicio)


func _physics_process(_delta: float) -> void:
	_comprobar_caida()


## Si el caballero cae al vacío pierde 1 corazón y reaparece en el último checkpoint (RN-03).
func _comprobar_caida() -> void:
	if _caballero.estado == Caballero.Estado.MUERTO:
		return
	if _caballero.global_position.y <= limite_caida_y:
		return
	EstadoJuego.recibir_dano(true)
	if EstadoJuego.corazones > 0:
		_caballero.reaparecer(EstadoJuego.obtener_punto_reaparicion(posicion_inicio))
	else:
		_caballero.cambiar_estado(Caballero.Estado.MUERTO)


## Color de la oscuridad con [param reunidos] objetivos: va de [member color_oscuridad] al blanco (HU-34).
func color_por_avance(reunidos: int) -> Color:
	return color_oscuridad.lerp(Color.WHITE, clampf(float(reunidos) / float(total_objetivos), 0.0, 1.0))


func _on_objetivos_cambiados(reunidos: int) -> void:
	var aclarar: Tween = create_tween()
	aclarar.tween_property(_oscuridad, "color", color_por_avance(reunidos), DURACION_ACLARAR)


## Derrota (RN-07): deja ver la animación de muerte y abre la pantalla de derrota.
func _on_jugador_murio() -> void:
	await get_tree().create_timer(PAUSA_ANTES_DE_PANTALLA).timeout
	GestorEscenas.cambiar_escena(GestorEscenas.DERROTA)


## Nivel completado (RN-06, RN-12): pasa al nivel siguiente o, tras el último, al final.
func _on_nivel_completado(_puntaje_final: int) -> void:
	await get_tree().create_timer(PAUSA_ANTES_DE_PANTALLA).timeout
	GestorEscenas.completar_nivel_actual()
