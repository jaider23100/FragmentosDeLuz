extends GutTest
## Pruebas de la corrección del abismo del nivel 2 (HU-46, hallazgo PT-02 de la ronda 1).
## En la ronda 1 murieron ahí 2 de los 3 testers que llegaron al nivel 2: no había checkpoint antes del
## abismo y, en su punto más lejano, la segunda plataforma quedaba a 74 px de la galería.

const EscenaCuevas: PackedScene = preload("res://scenes/niveles/nivel_cuevas.tscn")
const EscenaCaballero: PackedScene = preload("res://scenes/jugador/caballero.tscn")
## El abismo va de la columna 56 a la 84 (bloques de 16 px).
const INICIO_ABISMO_X: float = 56 * 16
const INICIO_GALERIA_X: float = 85 * 16


func test_hay_un_checkpoint_antes_del_abismo() -> void:
	var nivel: NivelCuevas = EscenaCuevas.instantiate()
	var checkpoint: Node2D = nivel.get_node("Objetos/CheckpointAbismo")
	assert_lt(checkpoint.position.x, INICIO_ABISMO_X, "PT-02: el checkpoint está antes del abismo")
	assert_gt(checkpoint.position.x, nivel.get_node("PosicionInicio").position.x, "y después del comienzo del nivel")
	nivel.free()


func test_desde_la_segunda_plataforma_se_llega_a_la_galeria_con_salto_simple() -> void:
	var nivel: NivelCuevas = EscenaCuevas.instantiate()
	var caballero: Caballero = EscenaCaballero.instantiate()
	# Distancia horizontal de un salto simple que cae a la misma altura.
	var alcance: float = caballero.velocidad * 2.0 * caballero.velocidad_salto / caballero.gravedad
	var plataforma: PlataformaMovil = nivel.get_node("Objetos/Plataforma2")
	var medio_ancho: float = (plataforma.get_node("CollisionShape2D").shape as RectangleShape2D).size.x / 2.0
	var borde_mas_lejano: float = plataforma.position.x + plataforma.recorrido.x + medio_ancho
	var hueco: float = INICIO_GALERIA_X - borde_mas_lejano
	assert_gt(hueco, 0.0, "La plataforma no se mete en la galería")
	assert_lt(hueco, alcance, "PT-02: en su punto más lejano, la galería queda a %.0f px (alcance %.0f px)" % [hueco, alcance])
	caballero.free()
	nivel.free()


func test_la_segunda_plataforma_no_es_mas_rapida_que_la_primera() -> void:
	var nivel: NivelCuevas = EscenaCuevas.instantiate()
	var p1: PlataformaMovil = nivel.get_node("Objetos/Plataforma1")
	var p2: PlataformaMovil = nivel.get_node("Objetos/Plataforma2")
	assert_lte(p2.recorrido.length() / p2.duracion, p1.recorrido.length() / p1.duracion + 0.5,
		"PT-02: la segunda plataforma va a la misma velocidad o más lenta que la primera")
	nivel.free()
