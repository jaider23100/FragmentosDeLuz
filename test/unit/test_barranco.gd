extends GutTest
## Pruebas de la corrección del barranco del nivel 1 (HU-45, hallazgo PT-01 de la ronda 1).
## En la ronda 1, 3 de 5 testers murieron en el foso con púas: medía 48 px de hondo, un salto simple
## sube unos 42 px y el cartel que enseña el doble salto estaba después del foso.

const EscenaBosque: PackedScene = preload("res://scenes/niveles/nivel_bosque.tscn")
const EscenaCaballero: PackedScene = preload("res://scenes/jugador/caballero.tscn")
## Columnas del foso del barranco y fila del suelo a su alrededor.
const COLUMNA_INICIO_FOSO: int = 48
const COLUMNA_FIN_FOSO: int = 50
const FILA_SUELO: int = 25
const TAMANO_BLOQUE: int = 16


## Primera fila con bloque en [param columna], buscando desde [param desde_fila] hacia abajo.
func _fila_del_fondo(terreno: TileMapLayer, columna: int, desde_fila: int) -> int:
	for fila: int in range(desde_fila, 40):
		if terreno.get_cell_source_id(Vector2i(columna, fila)) != -1:
			return fila
	return -1


func test_del_foso_se_sale_con_un_salto_simple() -> void:
	var nivel: Node = EscenaBosque.instantiate()
	var caballero: Caballero = EscenaCaballero.instantiate()
	var altura_salto: float = caballero.velocidad_salto * caballero.velocidad_salto / (2.0 * caballero.gravedad)
	var terreno: TileMapLayer = nivel.get_node("Terreno")
	for columna: int in range(COLUMNA_INICIO_FOSO, COLUMNA_FIN_FOSO + 1):
		var fondo: int = _fila_del_fondo(terreno, columna, FILA_SUELO)
		var hondo: float = (fondo - FILA_SUELO) * TAMANO_BLOQUE
		assert_gt(hondo, 0.0, "Sigue habiendo foso en la columna %d" % columna)
		assert_lt(hondo + 8.0, altura_salto,
			"PT-01: el foso (%.0f px) se sale con un salto simple (%.0f px) y 8 px de margen" % [hondo, altura_salto])
	caballero.free()
	nivel.free()


func test_las_puas_estan_en_el_fondo_del_foso() -> void:
	var nivel: Node = EscenaBosque.instantiate()
	var fondo_y: float = _fila_del_fondo(nivel.get_node("Terreno"), COLUMNA_INICIO_FOSO, FILA_SUELO) * TAMANO_BLOQUE
	for nombre: String in ["Puas1", "Puas2", "Puas3"]:
		assert_eq(nivel.get_node("Objetos/" + nombre).position.y, fondo_y, "%s apoyadas en el fondo del foso" % nombre)
	nivel.free()


func test_el_cartel_del_doble_salto_esta_antes_del_foso() -> void:
	var nivel: Node = EscenaBosque.instantiate()
	var cartel: Node2D = nivel.get_node("Objetos/Cartel2")
	assert_lt(cartel.position.x, float(COLUMNA_INICIO_FOSO * TAMANO_BLOQUE),
		"PT-01: el jugador lee cómo usar el doble salto antes de llegar al foso")
	nivel.free()
