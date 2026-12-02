extends GutTest
## Pruebas de la carga de escenas en segundo plano (HU-44, rendimiento).


func test_precargar_deja_la_escena_lista_sin_congelar() -> void:
	var ruta: String = GestorEscenas.CREDITOS
	GestorEscenas.precargar(ruta)
	assert_true(GestorEscenas.esta_precargada(ruta), "HU-44: la escena queda pedida al hilo de carga")
	var escena: PackedScene = await GestorEscenas._obtener_escena(ruta)
	assert_not_null(escena, "HU-44: la escena cargada en segundo plano se puede usar")
	assert_false(GestorEscenas.esta_precargada(ruta), "Al usarla deja de estar pendiente")


func test_precargar_dos_veces_la_misma_ruta_no_la_repite() -> void:
	var ruta: String = GestorEscenas.PUNTUACIONES
	GestorEscenas.precargar(ruta)
	GestorEscenas.precargar(ruta)
	assert_true(GestorEscenas.esta_precargada(ruta), "Sigue pedida una sola vez")
	assert_not_null(await GestorEscenas._obtener_escena(ruta), "Y se obtiene normalmente")


func test_precargar_una_ruta_inexistente_no_hace_nada() -> void:
	GestorEscenas.precargar("res://no_existe.tscn")
	GestorEscenas.precargar("")
	assert_false(GestorEscenas.esta_precargada("res://no_existe.tscn"), "CU-01 E1: una ruta que no existe no se pide")


func test_sin_precargar_la_escena_se_carga_igual() -> void:
	assert_not_null(await GestorEscenas._obtener_escena(GestorEscenas.MENU), "Sin precarga se carga en el momento")


func test_la_pantalla_de_historia_precarga_el_nivel_siguiente() -> void:
	var historia: PantallaNarrativa = (load(GestorEscenas.HACIA_TORRE) as PackedScene).instantiate()
	add_child_autofree(historia)
	assert_true(GestorEscenas.esta_precargada(historia.escena_siguiente),
		"HU-44: mientras se lee la historia se carga el nivel que sigue")
	await GestorEscenas._obtener_escena(historia.escena_siguiente)
