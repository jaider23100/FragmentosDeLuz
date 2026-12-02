extends GutTest
## Pruebas de las plataformas móviles (HU-33).

const EscenaPlataforma: PackedScene = preload("res://scenes/objetos/plataforma_movil.tscn")


func test_la_plataforma_llega_al_otro_extremo_y_vuelve() -> void:
	var plataforma: PlataformaMovil = EscenaPlataforma.instantiate()
	plataforma.recorrido = Vector2(40.0, 0.0)
	plataforma.duracion = 0.3
	plataforma.pausa = 0.2
	add_child_autofree(plataforma)
	var inicio: Vector2 = plataforma.position
	await wait_seconds(0.4)
	assert_almost_eq(plataforma.position.x, inicio.x + 40.0, 1.0, "HU-33: llegó al otro extremo")
	await wait_seconds(0.6)
	assert_almost_eq(plataforma.position.x, inicio.x, 1.0, "HU-33: volvió al punto de partida")


func test_la_plataforma_es_de_un_solo_sentido() -> void:
	var plataforma: PlataformaMovil = EscenaPlataforma.instantiate()
	add_child_autofree(plataforma)
	assert_true((plataforma.get_node("CollisionShape2D") as CollisionShape2D).one_way_collision,
		"HU-33: se atraviesa desde abajo y se pisa desde arriba")
