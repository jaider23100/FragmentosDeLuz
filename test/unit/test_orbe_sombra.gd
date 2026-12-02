extends GutTest
## Pruebas del orbe de sombra que lanza Morvak (HU-39).

const EscenaOrbe: PackedScene = preload("res://scenes/enemigos/orbe_sombra.tscn")
const EscenaCaballero: PackedScene = preload("res://scenes/jugador/caballero.tscn")


func before_each() -> void:
	EstadoJuego.reiniciar()


func test_el_orbe_quita_un_corazon_y_desaparece() -> void:
	var caballero: Caballero = EscenaCaballero.instantiate()
	add_child_autofree(caballero)
	var orbe: OrbeSombra = EscenaOrbe.instantiate()
	add_child(orbe)
	orbe._on_body_entered(caballero)
	assert_eq(EstadoJuego.corazones, EstadoJuego.MAX_CORAZONES - 1, "HU-39: el orbe quita 1 corazón")
	assert_true(orbe.is_queued_for_deletion(), "HU-39: el orbe desaparece al golpear")


func test_la_espada_destruye_el_orbe_sin_dano() -> void:
	var orbe: OrbeSombra = EscenaOrbe.instantiate()
	add_child(orbe)
	orbe._on_area_entered(Area2D.new())
	assert_true(orbe.is_queued_for_deletion(), "HU-39: la espada lo destruye")
	assert_eq(EstadoJuego.corazones, EstadoJuego.MAX_CORAZONES, "Sin quitar corazones")


func test_el_orbe_avanza_y_se_borra_solo() -> void:
	var orbe: OrbeSombra = EscenaOrbe.instantiate()
	orbe.velocidad = Vector2(100.0, 0.0)
	orbe.duracion = 0.3
	add_child(orbe)
	var x0: float = orbe.position.x
	await wait_seconds(0.15)
	assert_gt(orbe.position.x, x0 + 5.0, "HU-39: avanza en línea recta")
	await wait_seconds(0.3)
	assert_false(is_instance_valid(orbe) and not orbe.is_queued_for_deletion(), "HU-39: se borra solo al terminar su tiempo")
