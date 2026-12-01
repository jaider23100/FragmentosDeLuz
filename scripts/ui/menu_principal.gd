class_name MenuPrincipal
extends Control
## Menú principal: iniciar partida, opciones, puntuaciones, créditos y salir; muestra el mejor puntaje (RF-18, RF-19, HU-31).

@onready var _boton_jugar: Button = %BotonJugar
@onready var _boton_opciones: Button = %BotonOpciones
@onready var _etiqueta_mejor: Label = %EtiquetaMejor
@onready var _contenedor: VBoxContainer = $Contenedor
@onready var _opciones: Opciones = %Opciones


func _ready() -> void:
	EstadoJuego.cambiar_fase(EstadoJuego.Fase.MENU)
	_etiqueta_mejor.text = "Mejor puntaje: %d" % GestorGuardado.mejor_puntaje
	_boton_jugar.grab_focus()


func _on_boton_jugar_pressed() -> void:
	GestorEscenas.iniciar_partida()


func _on_boton_opciones_pressed() -> void:
	_contenedor.visible = false
	_opciones.abrir()


func _on_opciones_cerrado() -> void:
	_contenedor.visible = true
	_boton_opciones.grab_focus()


func _on_boton_puntuaciones_pressed() -> void:
	GestorEscenas.cambiar_escena(GestorEscenas.PUNTUACIONES)


func _on_boton_creditos_pressed() -> void:
	GestorEscenas.cambiar_escena(GestorEscenas.CREDITOS)


func _on_boton_salir_pressed() -> void:
	get_tree().quit()
