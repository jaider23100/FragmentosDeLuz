class_name MenuPrincipal
extends Control
## Menú principal: partida nueva, continuar, seleccionar nivel, opciones, puntuaciones, créditos y salir;
## muestra el mejor puntaje (RF-18, RF-19, HU-31, HU-37).

@onready var _boton_jugar: Button = %BotonJugar
@onready var _boton_continuar: Button = %BotonContinuar
@onready var _boton_opciones: Button = %BotonOpciones
@onready var _etiqueta_mejor: Label = %EtiquetaMejor
@onready var _contenedor: VBoxContainer = $Contenedor
@onready var _opciones: Opciones = %Opciones


func _ready() -> void:
	EstadoJuego.cambiar_fase(EstadoJuego.Fase.MENU)
	_etiqueta_mejor.text = "Mejor puntaje: %d" % GestorGuardado.mejor_puntaje
	_boton_continuar.visible = nivel_para_continuar() > 1
	_boton_jugar.grab_focus()


func _on_boton_jugar_pressed() -> void:
	GestorEscenas.iniciar_partida()


## Nivel al que lleva Continuar: el último desbloqueado que existe en la campaña (HU-37).
func nivel_para_continuar() -> int:
	return mini(GestorGuardado.nivel_desbloqueado, GestorEscenas.niveles.size())


func _on_boton_continuar_pressed() -> void:
	GestorEscenas.cargar_nivel(nivel_para_continuar())


func _on_boton_seleccionar_pressed() -> void:
	GestorEscenas.cambiar_escena(GestorEscenas.SELECCION_NIVEL)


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
