extends Node
## Cambia entre las pantallas del juego con rutas centralizadas y lleva la progresión entre niveles
## (autoload GestorEscenas, HU-32).
##
## Cada cambio hace un fundido a negro: la pantalla se oscurece, se carga la escena nueva y se aclara.
## Mientras dura el fundido el juego queda en pausa y no se acepta otro cambio, para que dos botones
## pulsados seguidos no abran dos escenas.

const MENU: String = "res://scenes/ui/menu_principal.tscn"
const INTRO: String = "res://scenes/narrativa/intro.tscn"
const NIVEL: String = "res://scenes/niveles/nivel_bosque.tscn"
const NIVEL_CUEVAS: String = "res://scenes/niveles/nivel_cuevas.tscn"
const HACIA_CUEVAS: String = "res://scenes/narrativa/hacia_cuevas.tscn"
const NIVEL_TORRE: String = "res://scenes/niveles/nivel_torre.tscn"
const HACIA_TORRE: String = "res://scenes/narrativa/hacia_torre.tscn"
const FINAL: String = "res://scenes/narrativa/final.tscn"
const VICTORIA: String = "res://scenes/ui/victoria.tscn"
const DERROTA: String = "res://scenes/ui/derrota.tscn"
const CREDITOS: String = "res://scenes/ui/creditos.tscn"
const PUNTUACIONES: String = "res://scenes/ui/puntuaciones.tscn"
const SELECCION_NIVEL: String = "res://scenes/ui/seleccion_nivel.tscn"

## Segundos que tarda la pantalla en oscurecerse (y lo mismo en aclararse).
const DURACION_FUNDIDO: float = 0.25
## Capa del fundido: por encima del HUD y de los menús.
const CAPA_FUNDIDO: int = 100

## true mientras hay un fundido en curso.
var en_transicion: bool = false
## Escenas de los niveles de la campaña, en orden (el nivel 1 es el primero).
var niveles: Array[String] = [NIVEL, NIVEL_CUEVAS, NIVEL_TORRE]
## Pantalla narrativa que se muestra antes de un nivel al llegar desde el anterior (HU-36).
## Clave: número del nivel que empieza. La pantalla abre ese nivel al terminar.
var narrativas_previas: Dictionary = {2: HACIA_CUEVAS, 3: HACIA_TORRE}
## Nivel que se está jugando (1 a niveles.size()).
var nivel_actual: int = 1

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
	nivel_actual = 1
	cambiar_escena(INTRO)


## Ruta de la escena del nivel que se está jugando (la usan Reintentar y Reiniciar).
func ruta_nivel_actual() -> String:
	return niveles[clampi(nivel_actual, 1, niveles.size()) - 1]


## Empieza el nivel [param numero] con una campaña nueva (0 puntos), desde Continuar o Seleccionar nivel.
func cargar_nivel(numero: int) -> void:
	EstadoJuego.reiniciar()
	nivel_actual = clampi(numero, 1, niveles.size())
	cambiar_escena(ruta_nivel_actual())


## Escena que sigue al completar el nivel actual: la historia que lleva al siguiente nivel (si la hay),
## el siguiente nivel o, tras el último, el final (HU-36).
func destino_tras_nivel() -> String:
	if nivel_actual < niveles.size():
		return narrativas_previas.get(nivel_actual + 1, niveles[nivel_actual])
	return FINAL


## Registra el nivel completado: desbloquea y guarda el siguiente (RN-12) y pasa a la escena que sigue.
func completar_nivel_actual() -> void:
	var destino: String = destino_tras_nivel()
	if nivel_actual < niveles.size():
		nivel_actual += 1
		GestorGuardado.desbloquear_nivel(nivel_actual)
	cambiar_escena(destino)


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
