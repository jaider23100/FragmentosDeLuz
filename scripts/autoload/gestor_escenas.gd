extends Node
## Cambia entre las pantallas del juego con rutas centralizadas (autoload GestorEscenas).
##
## Cada cambio hace un fundido a negro: la pantalla se oscurece, se carga la escena nueva y se aclara.
## Mientras dura el fundido el juego queda en pausa y no se acepta otro cambio, para que dos botones
## pulsados seguidos no abran dos escenas.

const MENU: String = "res://scenes/ui/menu_principal.tscn"
const INTRO: String = "res://scenes/narrativa/intro.tscn"
const NIVEL: String = "res://scenes/niveles/nivel_bosque.tscn"
const FINAL: String = "res://scenes/narrativa/final.tscn"
const VICTORIA: String = "res://scenes/ui/victoria.tscn"
const DERROTA: String = "res://scenes/ui/derrota.tscn"
const CREDITOS: String = "res://scenes/ui/creditos.tscn"
const PUNTUACIONES: String = "res://scenes/ui/puntuaciones.tscn"

## Segundos que tarda la pantalla en oscurecerse (y lo mismo en aclararse).
const DURACION_FUNDIDO: float = 0.25
## Capa del fundido: por encima del HUD y de los menús.
const CAPA_FUNDIDO: int = 100

## true mientras hay un fundido en curso.
var en_transicion: bool = false

var _capa: CanvasLayer
var _velo: ColorRect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_capa = CanvasLayer.new()
	_capa.layer = CAPA_FUNDIDO
	add_child(_capa)
	_velo = ColorRect.new()
	_velo.color = Color.BLACK
	_velo.modulate.a = 0.0
	_velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_velo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_capa.add_child(_velo)


## Carga la escena de [param ruta] con un fundido a negro. Si no existe o falla, vuelve al menú (CU-01 E1).
func cambiar_escena(ruta: String) -> void:
	if en_transicion:
		return
	en_transicion = true
	_velo.mouse_filter = Control.MOUSE_FILTER_STOP
	get_tree().paused = true
	await _fundir(1.0)
	_cargar(ruta)
	# Se espera un cuadro para que la escena nueva ya esté dibujada antes de aclarar.
	await get_tree().process_frame
	get_tree().paused = false
	await _fundir(0.0)
	_velo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	en_transicion = false


## Reinicia el estado de la partida y abre la primera pantalla del juego (CU-01).
func iniciar_partida() -> void:
	EstadoJuego.reiniciar()
	cambiar_escena(INTRO)


func _cargar(ruta: String) -> void:
	if not ResourceLoader.exists(ruta):
		push_error("Escena no encontrada: %s" % ruta)
		_volver_al_menu(ruta)
		return
	var error: Error = get_tree().change_scene_to_file(ruta)
	if error != OK:
		push_error("No se pudo cargar %s: %s" % [ruta, error_string(error)])
		_volver_al_menu(ruta)


func _fundir(alfa: float) -> void:
	var animacion: Tween = create_tween()
	animacion.tween_property(_velo, "modulate:a", alfa, DURACION_FUNDIDO)
	await animacion.finished


func _volver_al_menu(ruta_fallida: String) -> void:
	if ruta_fallida != MENU:
		get_tree().change_scene_to_file(MENU)
