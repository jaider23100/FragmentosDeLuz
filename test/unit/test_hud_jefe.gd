extends GutTest
## Pruebas de la barra de vida del jefe en el HUD (HU-43).

const EscenaHud: PackedScene = preload("res://scenes/ui/hud.tscn")
const EscenaMorvak: PackedScene = preload("res://scenes/enemigos/morvak.tscn")


func before_each() -> void:
	EstadoJuego.reiniciar()
	EstadoJuego.iniciar_nivel(1, "Morvak")


func test_la_barra_aparece_baja_y_desaparece() -> void:
	var raiz := Node2D.new()
	add_child_autofree(raiz)
	var morvak: Morvak = EscenaMorvak.instantiate()
	raiz.add_child(morvak)
	var hud: Hud = EscenaHud.instantiate()
	raiz.add_child(hud)
	await wait_process_frames(2)
	var jefe: Control = hud.get_node("%Jefe")
	var barra: ProgressBar = hud.get_node("%BarraJefe")
	assert_false(jefe.visible, "HU-43: antes del combate no hay barra")
	morvak.iniciar_combate()
	assert_true(jefe.visible, "HU-43: al empezar el combate aparece la barra")
	assert_eq(barra.value, 9.0, "HU-43: empieza llena")
	morvak._cambiar(Morvak.Estado.VULNERABLE, 2.0)
	morvak.recibir_golpe()
	assert_eq(barra.value, 8.0, "HU-43: baja con cada golpe")
	for i: int in 8:
		morvak._cambiar(Morvak.Estado.VULNERABLE, 2.0)
		morvak.recibir_golpe()
	assert_false(jefe.visible, "HU-43: al vencerlo la barra desaparece")


func test_en_un_nivel_sin_jefe_no_hay_barra() -> void:
	var hud: Hud = EscenaHud.instantiate()
	add_child_autofree(hud)
	await wait_process_frames(2)
	assert_false(hud.get_node("%Jefe").visible, "HU-43: sin jefe la barra no se muestra")
