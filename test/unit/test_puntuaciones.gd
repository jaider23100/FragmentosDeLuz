extends GutTest
## Pruebas de la pantalla de tabla de puntuaciones (HU-31, RN-11).

const EscenaPuntuaciones: PackedScene = preload("res://scenes/ui/puntuaciones.tscn")


func test_muestra_las_puntuaciones_en_orden_con_su_puesto() -> void:
	var pantalla: Puntuaciones = EscenaPuntuaciones.instantiate()
	add_child_autofree(pantalla)
	pantalla.mostrar([1200, 900, 700] as Array[int])
	assert_eq(pantalla.textos_filas(), PackedStringArray(["1.   1200 pts", "2.   900 pts", "3.   700 pts"]),
		"HU-31: tres filas con puesto y puntaje, de mayor a menor")
	assert_false(pantalla.get_node("%EtiquetaVacia").visible, "Con puntajes no se muestra el aviso")


func test_sin_puntuaciones_muestra_el_aviso() -> void:
	var pantalla: Puntuaciones = EscenaPuntuaciones.instantiate()
	add_child_autofree(pantalla)
	pantalla.mostrar([] as Array[int])
	assert_eq(pantalla.textos_filas().size(), 0, "HU-31: sin puntajes no hay filas")
	assert_true(pantalla.get_node("%EtiquetaVacia").visible, "HU-31: se muestra «Todavía no hay puntuaciones»")
