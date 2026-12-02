extends GutTest
## Pruebas de Continuar y Seleccionar nivel (HU-37, RN-12).

const EscenaSeleccion: PackedScene = preload("res://scenes/ui/seleccion_nivel.tscn")
const EscenaMenu: PackedScene = preload("res://scenes/ui/menu_principal.tscn")
const RUTA_PRUEBA: String = "user://prueba_seleccion.cfg"

var _niveles_previos: Array[String]


func before_each() -> void:
	_niveles_previos = GestorEscenas.niveles.duplicate()
	GestorEscenas.niveles = ["res://nivel_1.tscn", "res://nivel_2.tscn", "res://nivel_3.tscn"] as Array[String]
	GestorGuardado.ruta = RUTA_PRUEBA
	GestorGuardado.ruta_anterior = ""
	GestorGuardado.cargar()


func after_each() -> void:
	GestorEscenas.niveles = _niveles_previos
	DirAccess.remove_absolute(RUTA_PRUEBA)
	GestorGuardado.ruta = GestorGuardado.RUTA
	GestorGuardado.ruta_anterior = GestorGuardado.RUTA_ANTERIOR
	GestorGuardado.cargar()


func test_solo_se_pueden_elegir_los_niveles_desbloqueados() -> void:
	var pantalla: SeleccionNivel = EscenaSeleccion.instantiate()
	add_child_autofree(pantalla)
	pantalla.mostrar(3, 2)
	var botones: Array[Button] = pantalla.botones()
	assert_eq(botones.size(), 3, "HU-37: un botón por nivel")
	assert_false(botones[0].disabled, "Nivel 1 disponible")
	assert_false(botones[1].disabled, "HU-37: nivel 2 desbloqueado")
	assert_true(botones[2].disabled, "HU-37: nivel 3 bloqueado")
	assert_string_contains(botones[2].text, "bloqueado")


func test_continuar_solo_aparece_con_un_nivel_desbloqueado_despues_del_primero() -> void:
	var menu: MenuPrincipal = EscenaMenu.instantiate()
	add_child_autofree(menu)
	assert_false(menu.get_node("%BotonContinuar").visible, "HU-37: sin progreso no hay Continuar")
	GestorGuardado.desbloquear_nivel(2)
	var menu2: MenuPrincipal = EscenaMenu.instantiate()
	add_child_autofree(menu2)
	assert_true(menu2.get_node("%BotonContinuar").visible, "HU-37: con el nivel 2 desbloqueado aparece Continuar")
	assert_eq(menu2.nivel_para_continuar(), 2, "HU-37: Continuar lleva al nivel 2")


func test_continuar_no_pasa_de_los_niveles_que_existen() -> void:
	GestorEscenas.niveles = ["res://nivel_1.tscn", "res://nivel_2.tscn"] as Array[String]
	GestorGuardado.desbloquear_nivel(3)
	var menu: MenuPrincipal = EscenaMenu.instantiate()
	add_child_autofree(menu)
	assert_eq(menu.nivel_para_continuar(), 2, "Si el nivel 3 aún no existe, Continuar lleva al 2")
