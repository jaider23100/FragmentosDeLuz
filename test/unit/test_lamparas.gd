extends GutTest
## Pruebas de las lámparas de cristal y de la cueva que se aclara (HU-34).

const EscenaLampara: PackedScene = preload("res://scenes/objetos/lampara.tscn")


func before_each() -> void:
	EstadoJuego.reiniciar()
	EstadoJuego.iniciar_nivel(3, "lámpara")


func after_each() -> void:
	EstadoJuego.reiniciar()


func test_la_lampara_se_enciende_una_sola_vez_y_cuenta_como_objetivo() -> void:
	var lampara: Lampara = EscenaLampara.instantiate()
	add_child_autofree(lampara)
	assert_true(lampara.encender(), "HU-34: la primera vez se enciende")
	assert_eq(EstadoJuego.fragmentos, 1, "HU-34: el contador suma 1")
	assert_eq(EstadoJuego.puntos, EstadoJuego.PUNTOS_FRAGMENTO, "Suma 100 puntos como un fragmento")
	assert_false(lampara.encender(), "HU-34: una lámpara encendida no vuelve a contar")
	assert_eq(EstadoJuego.fragmentos, 1)


func test_la_cueva_se_aclara_con_cada_lampara() -> void:
	var nivel := Nivel.new()
	nivel.total_objetivos = 3
	nivel.color_oscuridad = Color(0.4, 0.4, 0.5)
	assert_eq(nivel.color_por_avance(0), Color(0.4, 0.4, 0.5), "Sin lámparas: oscuridad completa")
	assert_gt(nivel.color_por_avance(2).v, nivel.color_por_avance(1).v, "HU-34: cada lámpara aclara un paso")
	assert_eq(nivel.color_por_avance(3), Color.WHITE, "HU-34: con las 3 la cueva queda sin oscuridad")
	nivel.free()
