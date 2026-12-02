extends GutTest
## Pruebas del nivel 2 · Cuevas de Valdoria (HU-35).

const EscenaCuevas: PackedScene = preload("res://scenes/niveles/nivel_cuevas.tscn")


func test_el_nivel_2_tiene_sus_elementos() -> void:
	var nivel: NivelCuevas = EscenaCuevas.instantiate()
	assert_eq(nivel.total_objetivos, 3, "HU-35: pide 3 lámparas")
	assert_eq(nivel.nombre_objetivo, "lámpara")
	assert_ne(nivel.color_oscuridad, Color.WHITE, "HU-35: la cueva empieza oscura")
	var objetos: Node = nivel.get_node("Objetos")
	var lamparas: int = objetos.get_children().filter(func(n: Node) -> bool: return n is Lampara).size()
	var plataformas: int = objetos.get_children().filter(func(n: Node) -> bool: return n is PlataformaMovil).size()
	assert_eq(lamparas, 3, "HU-35: tres lámparas de cristal")
	assert_eq(plataformas, 3, "HU-35: tres plataformas móviles (dos horizontales y una vertical)")
	assert_true(objetos.get_node("Salida") is Santuario, "HU-35: la salida usa la lógica del santuario")
	assert_gt(nivel.get_node("Enemigos").get_child_count(), 0, "HU-35: tiene enemigos")
	nivel.free()


func test_la_salida_no_abre_sin_las_tres_lamparas() -> void:
	EstadoJuego.reiniciar()
	EstadoJuego.iniciar_nivel(3, "lámpara")
	EstadoJuego.recoger_fragmento()
	assert_false(EstadoJuego.puede_ganar(), "HU-35: con 1 de 3 no se puede salir")
	assert_eq(EstadoJuego.mensaje_faltantes(), "Faltan 2 lámparas", "HU-35: la salida dice cuántas faltan")
	EstadoJuego.reiniciar()
