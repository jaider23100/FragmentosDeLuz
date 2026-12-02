extends GutTest
## Pruebas de Morvak, el jefe final (HU-40).

const EscenaMorvak: PackedScene = preload("res://scenes/enemigos/morvak.tscn")

var _raiz: Node2D


func before_each() -> void:
	EstadoJuego.reiniciar()
	EstadoJuego.iniciar_nivel(1, "Morvak")
	_raiz = Node2D.new()
	add_child_autofree(_raiz)


func _crear() -> Morvak:
	var morvak: Morvak = EscenaMorvak.instantiate()
	_raiz.add_child(morvak)
	return morvak


func test_espera_hasta_que_empieza_el_combate() -> void:
	var morvak: Morvak = _crear()
	assert_eq(morvak.estado, Morvak.Estado.ESPERA, "HU-40: empieza esperando")
	watch_signals(morvak)
	morvak.iniciar_combate()
	assert_eq(morvak.estado, Morvak.Estado.FLOTANDO, "HU-40: al empezar el combate flota")
	assert_signal_emitted(morvak, "combate_iniciado")


func test_solo_recibe_dano_cuando_esta_vulnerable() -> void:
	var morvak: Morvak = _crear()
	morvak.iniciar_combate()
	morvak.recibir_golpe()
	assert_eq(morvak.vida, morvak.vida_maxima, "HU-40: flotando no recibe daño")
	morvak._cambiar(Morvak.Estado.VULNERABLE, 2.0)
	morvak.recibir_golpe()
	assert_eq(morvak.vida, morvak.vida_maxima - 1, "HU-40: vulnerable pierde 1 de vida")
	assert_eq(morvak.estado, Morvak.Estado.HERIDO, "Y queda herido un momento")


func test_cambia_de_fase_cada_tercio_de_vida() -> void:
	var morvak: Morvak = _crear()
	morvak.iniciar_combate()
	for i: int in 3:
		morvak._cambiar(Morvak.Estado.VULNERABLE, 2.0)
		morvak.recibir_golpe()
	assert_eq(morvak.fase, 2, "HU-40: tras perder un tercio pasa a la fase 2")
	for i: int in 3:
		morvak._cambiar(Morvak.Estado.VULNERABLE, 2.0)
		morvak.recibir_golpe()
	assert_eq(morvak.fase, 3, "HU-40: tras perder dos tercios pasa a la fase 3")


func test_en_cada_fase_lanza_un_orbe_mas() -> void:
	var morvak: Morvak = _crear()
	assert_eq(morvak.atacar(Vector2(-100, 0)).size(), 1, "HU-40: fase 1, un orbe")
	morvak.fase = 3
	var orbes: Array[OrbeSombra] = morvak.atacar(Vector2(-100, 0))
	assert_eq(orbes.size(), 3, "HU-40: fase 3, tres orbes en abanico")
	assert_ne(orbes[0].velocidad, orbes[2].velocidad, "Salen en direcciones distintas")


func test_vencerlo_completa_el_nivel() -> void:
	var morvak: Morvak = _crear()
	morvak.iniciar_combate()
	watch_signals(EstadoJuego)
	watch_signals(morvak)
	for i: int in morvak.vida_maxima:
		morvak._cambiar(Morvak.Estado.VULNERABLE, 2.0)
		morvak.recibir_golpe()
	assert_eq(morvak.estado, Morvak.Estado.VENCIDO, "HU-40: con vida 0 queda vencido")
	assert_signal_emitted(morvak, "vencido")
	assert_signal_emitted(EstadoJuego, "nivel_completado", "HU-40: vencerlo completa el nivel")
