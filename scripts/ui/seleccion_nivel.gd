class_name SeleccionNivel
extends Control
## Pantalla de selección de nivel (HU-37): un botón por nivel de la campaña; solo se pueden elegir los
## desbloqueados (GestorGuardado.nivel_desbloqueado, RN-12).

## Nombres de los niveles, en el mismo orden que GestorEscenas.niveles.
const NOMBRES: Array[String] = ["Bosque Marchito", "Cuevas de Valdoria", "Torre de Morvak"]

@onready var _lista: VBoxContainer = %Lista
@onready var _boton_volver: Button = %BotonVolver


func _ready() -> void:
	mostrar(GestorEscenas.niveles.size(), GestorGuardado.nivel_desbloqueado)


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_boton_volver_pressed()


## Crea un botón por cada uno de los [param cantidad] niveles; los que pasan de [param desbloqueado]
## quedan deshabilitados.
func mostrar(cantidad: int, desbloqueado: int) -> void:
	for boton: Node in _lista.get_children():
		boton.queue_free()
	var primero: Button = null
	for i: int in cantidad:
		var numero: int = i + 1
		var boton := Button.new()
		var nombre: String = NOMBRES[i] if i < NOMBRES.size() else "Nivel %d" % numero
		boton.add_theme_font_size_override("font_size", 8)
		boton.disabled = numero > desbloqueado
		boton.text = "%d. %s" % [numero, nombre] + ("  (bloqueado)" if boton.disabled else "")
		boton.pressed.connect(GestorEscenas.cargar_nivel.bind(numero))
		_lista.add_child(boton)
		if primero == null and not boton.disabled:
			primero = boton
	if primero != null:
		primero.grab_focus.call_deferred()
	else:
		_boton_volver.grab_focus.call_deferred()


## Botones de nivel en pantalla, en orden (lo usan las pruebas).
func botones() -> Array[Button]:
	var lista: Array[Button] = []
	for nodo: Node in _lista.get_children():
		if not nodo.is_queued_for_deletion():
			lista.append(nodo as Button)
	return lista


func _on_boton_volver_pressed() -> void:
	GestorEscenas.cambiar_escena(GestorEscenas.MENU)
