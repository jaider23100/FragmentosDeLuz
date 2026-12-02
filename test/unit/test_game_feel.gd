extends GutTest
## Pruebas de la sacudida de cámara y del humo al vencer un enemigo (HU-29).

const EscenaCaballero: PackedScene = preload("res://scenes/jugador/caballero.tscn")
const EscenaSlime: PackedScene = preload("res://scenes/enemigos/slime.tscn")


func before_each() -> void:
	EstadoJuego.reiniciar()


func test_perder_un_corazon_sacude_la_camara() -> void:
	var caballero: Caballero = EscenaCaballero.instantiate()
	add_child_autofree(caballero)
	var camara: CamaraSacudida = caballero.get_node("Camera2D")
	assert_eq(camara.trauma, 0.0, "Sin daño no hay sacudida")
	EstadoJuego.recibir_dano(true)
	assert_almost_eq(camara.trauma, camara.trauma_por_dano, 0.001, "HU-29: el daño suma trauma")
	camara.agregar_trauma(1.0)
	# El desplazamiento es al azar y en un cuadro puede redondearse a 0: se mira durante 10 cuadros.
	var se_movio: bool = false
	for i: int in 10:
		await wait_process_frames(1)
		se_movio = se_movio or camara.offset != Vector2.ZERO
	assert_true(se_movio, "HU-29: la cámara se desplaza mientras dura el trauma")


func test_recuperar_corazones_no_sacude() -> void:
	var caballero: Caballero = EscenaCaballero.instantiate()
	add_child_autofree(caballero)
	EstadoJuego.reiniciar()
	assert_eq((caballero.get_node("Camera2D") as CamaraSacudida).trauma, 0.0, "HU-29: reiniciar no sacude")


func test_la_sacudida_se_apaga_sola() -> void:
	var caballero: Caballero = EscenaCaballero.instantiate()
	add_child_autofree(caballero)
	var camara: CamaraSacudida = caballero.get_node("Camera2D")
	camara.agregar_trauma(1.0)
	await wait_seconds(1.0 / camara.decaimiento + 0.1)
	assert_eq(camara.trauma, 0.0, "HU-29: el trauma decae hasta 0")
	assert_eq(camara.offset, Vector2.ZERO, "HU-29: la cámara vuelve a su lugar")


func test_vencer_un_enemigo_suelta_humo() -> void:
	var raiz := Node2D.new()
	add_child_autofree(raiz)
	var slime: Enemigo = EscenaSlime.instantiate()
	raiz.add_child(slime)
	slime.recibir_golpe()
	var humos: Array[Node] = raiz.get_children().filter(func(n: Node) -> bool: return n is HumoSombra)
	assert_eq(humos.size(), 1, "HU-29: al morir aparece el humo de sombra")
