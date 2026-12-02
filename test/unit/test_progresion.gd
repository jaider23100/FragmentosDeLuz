extends GutTest
## Pruebas de la estructura de varios niveles (HU-32, RN-13).

var _niveles_previos: Array[String]
var _nivel_previo: int


func before_each() -> void:
	_niveles_previos = GestorEscenas.niveles.duplicate()
	_nivel_previo = GestorEscenas.nivel_actual
	EstadoJuego.reiniciar()


func after_each() -> void:
	GestorEscenas.niveles = _niveles_previos
	GestorEscenas.nivel_actual = _nivel_previo
	EstadoJuego.reiniciar()


func test_cada_nivel_define_sus_objetivos() -> void:
	EstadoJuego.iniciar_nivel(3, "lámpara")
	assert_eq(EstadoJuego.total_objetivos, 3, "HU-32: el nivel pide 3 objetivos")
	for i: int in 2:
		EstadoJuego.recoger_fragmento()
	assert_false(EstadoJuego.puede_ganar(), "Con 2 de 3 todavía no gana")
	assert_eq(EstadoJuego.mensaje_faltantes(), "Falta 1 lámpara", "HU-32: el mensaje usa el nombre del objetivo")
	EstadoJuego.recoger_fragmento()
	EstadoJuego.recoger_fragmento()
	assert_eq(EstadoJuego.fragmentos, 3, "No pasa del total del nivel")
	assert_true(EstadoJuego.puede_ganar(), "HU-32: con 3 de 3 gana")


func test_el_puntaje_se_acumula_entre_niveles() -> void:
	for i: int in 5:
		EstadoJuego.recoger_fragmento()  # 500 puntos
	EstadoJuego.recibir_dano()  # quedan 2 corazones: bono 200
	assert_eq(EstadoJuego.completar_nivel(), 700, "Nivel 1: 500 + 200")
	assert_eq(EstadoJuego.puntos_campana, 700, "RN-13: el puntaje final queda en la campaña")
	EstadoJuego.iniciar_nivel(3, "lámpara")
	assert_eq(EstadoJuego.puntos, 700, "RN-13: el nivel 2 empieza con los 700 puntos")
	assert_eq(EstadoJuego.corazones, EstadoJuego.MAX_CORAZONES, "RN-10: cada nivel empieza con 3 corazones")


func test_reintentar_un_nivel_vuelve_a_los_puntos_de_la_campana() -> void:
	EstadoJuego.puntos_campana = 700
	EstadoJuego.iniciar_nivel(3, "lámpara")
	EstadoJuego.registrar_enemigo_derrotado()
	EstadoJuego.registrar_moneda()
	assert_eq(EstadoJuego.puntos, 760)
	EstadoJuego.iniciar_nivel(3, "lámpara")  # Reintentar tras perder
	assert_eq(EstadoJuego.puntos, 700, "RN-13: al reintentar se pierden solo los puntos del nivel en curso")


func test_partida_nueva_vuelve_a_cero() -> void:
	EstadoJuego.puntos_campana = 700
	EstadoJuego.reiniciar()
	assert_eq(EstadoJuego.puntos, 0, "RN-10: una partida nueva empieza en 0")
	assert_eq(EstadoJuego.total_objetivos, EstadoJuego.TOTAL_FRAGMENTOS, "Y con los 5 fragmentos del nivel 1")


func test_entre_el_nivel_1_y_el_2_se_cuenta_la_historia() -> void:
	GestorEscenas.nivel_actual = 1
	assert_eq(GestorEscenas.niveles.size(), 3, "HU-41: la campaña tiene el bosque, las cuevas y la torre")
	assert_eq(GestorEscenas.destino_tras_nivel(), GestorEscenas.HACIA_CUEVAS,
		"HU-36: tras el bosque va la pantalla que lleva a las cuevas")
	var pantalla: PantallaNarrativa = (load(GestorEscenas.HACIA_CUEVAS) as PackedScene).instantiate()
	assert_eq(pantalla.escena_siguiente, GestorEscenas.NIVEL_CUEVAS, "HU-36: esa pantalla abre el nivel 2")
	assert_eq(pantalla.textos.size(), 3, "HU-36: tres textos")
	pantalla.free()


func test_entre_el_nivel_2_y_el_3_y_al_final_se_cierra_la_historia() -> void:
	GestorEscenas.nivel_actual = 2
	assert_eq(GestorEscenas.destino_tras_nivel(), GestorEscenas.HACIA_TORRE,
		"HU-42: tras las cuevas va la pantalla que lleva a la torre")
	var hacia_torre: PantallaNarrativa = (load(GestorEscenas.HACIA_TORRE) as PackedScene).instantiate()
	assert_eq(hacia_torre.escena_siguiente, GestorEscenas.NIVEL_TORRE, "HU-42: esa pantalla abre el nivel 3")
	hacia_torre.free()
	GestorEscenas.nivel_actual = 3
	assert_eq(GestorEscenas.destino_tras_nivel(), GestorEscenas.FINAL, "HU-42: tras vencer a Morvak va el final")
	var final: PantallaNarrativa = (load(GestorEscenas.FINAL) as PackedScene).instantiate()
	assert_string_contains(final.textos[0], "Morvak", "HU-42: el final cuenta la derrota de Morvak")
	assert_eq(final.escena_siguiente, GestorEscenas.VICTORIA, "HU-42: el final lleva a la victoria")
	final.free()


func test_tras_el_ultimo_nivel_sigue_el_final() -> void:
	var narrativas: Dictionary = GestorEscenas.narrativas_previas
	GestorEscenas.narrativas_previas = {}
	GestorEscenas.niveles = ["res://nivel_1.tscn", "res://nivel_2.tscn"] as Array[String]
	GestorEscenas.nivel_actual = 1
	assert_eq(GestorEscenas.destino_tras_nivel(), "res://nivel_2.tscn", "HU-32: tras el nivel 1 sigue el nivel 2")
	assert_eq(GestorEscenas.ruta_nivel_actual(), "res://nivel_1.tscn", "Reintentar recarga el nivel en curso")
	GestorEscenas.nivel_actual = 2
	assert_eq(GestorEscenas.destino_tras_nivel(), GestorEscenas.FINAL, "HU-32: tras el último nivel sigue el final")
	GestorEscenas.narrativas_previas = narrativas
