extends GutTest
## Pruebas de las plataformas que se derrumban (HU-38).

const EscenaDerrumbe: PackedScene = preload("res://scenes/objetos/plataforma_derrumbe.tscn")


func before_each() -> void:
	EstadoJuego.reiniciar()


func test_la_plataforma_tiembla_cae_y_reaparece() -> void:
	var plataforma: PlataformaDerrumbe = EscenaDerrumbe.instantiate()
	plataforma.tiempo_temblor = 0.2
	plataforma.tiempo_reaparecer = 0.4
	add_child_autofree(plataforma)
	assert_true(plataforma.pisar(), "HU-38: al pisarla empieza a temblar")
	assert_eq(plataforma.estado, PlataformaDerrumbe.Estado.TEMBLANDO)
	assert_false(plataforma.pisar(), "Pisarla otra vez mientras tiembla no reinicia el tiempo")
	await wait_seconds(0.3)
	assert_eq(plataforma.estado, PlataformaDerrumbe.Estado.CAIDA, "HU-38: después del temblor cae")
	assert_true((plataforma.get_node("CollisionShape2D") as CollisionShape2D).disabled, "Al caer ya no se puede pisar")
	await wait_seconds(0.5)
	assert_eq(plataforma.estado, PlataformaDerrumbe.Estado.FIRME, "HU-38: vuelve a su lugar")
	assert_false((plataforma.get_node("CollisionShape2D") as CollisionShape2D).disabled, "Y se puede pisar otra vez")
