class_name Puntuaciones
extends Control
## Tabla de puntuaciones: muestra las cinco mejores guardadas, de mayor a menor (HU-31, RN-11).

## Texto de cada fila: puesto y puntaje.
const FORMATO_FILA: String = "%d.   %d pts"

@onready var _lista: VBoxContainer = %Lista
@onready var _etiqueta_vacia: Label = %EtiquetaVacia
@onready var _boton_volver: Button = %BotonVolver


func _ready() -> void:
	mostrar(GestorGuardado.puntuaciones)
	_boton_volver.grab_focus()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_boton_volver_pressed()


## Llena la lista con [param puntajes] (ya ordenados); si no hay ninguno, muestra el aviso.
func mostrar(puntajes: Array[int]) -> void:
	for fila: Node in _lista.get_children():
		fila.queue_free()
	for i: int in puntajes.size():
		var etiqueta := Label.new()
		etiqueta.text = FORMATO_FILA % [i + 1, puntajes[i]]
		etiqueta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		etiqueta.add_theme_font_size_override("font_size", 8)
		if i == 0:
			etiqueta.add_theme_color_override("font_color", Color(0.949, 0.757, 0.306))
		_lista.add_child(etiqueta)
	_etiqueta_vacia.visible = puntajes.is_empty()


## Textos de las filas en pantalla, en orden (lo usan las pruebas).
func textos_filas() -> PackedStringArray:
	var textos := PackedStringArray()
	for fila: Node in _lista.get_children():
		if not fila.is_queued_for_deletion():
			textos.append((fila as Label).text)
	return textos


func _on_boton_volver_pressed() -> void:
	GestorEscenas.cambiar_escena(GestorEscenas.MENU)
