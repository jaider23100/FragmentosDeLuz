extends GutTest
## Pruebas del nivel 3 · Torre de Morvak (HU-41).

const EscenaTorre: PackedScene = preload("res://scenes/niveles/nivel_torre.tscn")


func test_la_torre_tiene_sus_elementos() -> void:
	var nivel: NivelTorre = EscenaTorre.instantiate()
	assert_eq(nivel.total_objetivos, 1, "HU-41: el objetivo es vencer a Morvak")
	assert_eq(nivel.limites_camara.size, Vector2i(640, 1600), "HU-41: nivel vertical de 640 x 1600")
	assert_gt(nivel.limite_caida_y, 1600.0, "La caída al vacío se mide debajo de la base de la torre")
	var objetos: Node = nivel.get_node("Objetos")
	var losas: int = objetos.get_children().filter(func(n: Node) -> bool: return n is PlataformaDerrumbe).size()
	var vientos: int = objetos.get_children().filter(func(n: Node) -> bool: return n is Viento).size()
	assert_eq(losas, 7, "HU-41: siete losas que se derrumban")
	assert_eq(vientos, 2, "HU-41: dos corrientes de viento")
	assert_true(objetos.get_node("PlataformaVertical") is PlataformaMovil, "HU-41: plataforma móvil vertical")
	assert_true(nivel.get_node("Enemigos/Morvak") is Morvak, "HU-41: Morvak espera en la sala")
	var estandartes: int = objetos.get_children().filter(func(n: Node) -> bool: return n is Checkpoint).size()
	assert_eq(estandartes, 2, "HU-41: dos estandartes, el segundo a la entrada de la sala")
	nivel.free()
