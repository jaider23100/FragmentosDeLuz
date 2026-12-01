extends Node
## Capturas de cada pantalla para el manual de usuario (no forma parte del juego).
##
## Uso: godot --path . res://herramientas/capturas_doc/capturar_manual.tscn -- <pantalla> <salida.png>
## Pantallas: menu, opciones, pausa, victoria, derrota, creditos. Usa un archivo de guardado de prueba.

const ESCENAS: Dictionary = {
	"menu": "res://scenes/ui/menu_principal.tscn",
	"opciones": "res://scenes/ui/menu_principal.tscn",
	"pausa": "res://scenes/niveles/nivel_bosque.tscn",
	"victoria": "res://scenes/ui/victoria.tscn",
	"derrota": "res://scenes/ui/derrota.tscn",
	"creditos": "res://scenes/ui/creditos.tscn",
}


func _ready() -> void:
	var argumentos: PackedStringArray = OS.get_cmdline_user_args()
	var pantalla: String = argumentos[0]
	var salida: String = argumentos[1]
	# Nunca se toca el guardado real del jugador.
	GestorGuardado.ruta = "user://captura_manual.cfg"
	GestorGuardado.ruta_anterior = ""
	GestorGuardado.cargar()
	GestorGuardado.puntuaciones.assign([1650])
	if pantalla == "victoria":
		EstadoJuego.reiniciar()
		for i: int in 5:
			EstadoJuego.recoger_fragmento()
		for i: int in 9:
			EstadoJuego.registrar_enemigo_derrotado()
		for i: int in 50:
			EstadoJuego.registrar_moneda()
		EstadoJuego.recibir_dano(true)
	elif pantalla == "derrota":
		EstadoJuego.reiniciar()
		for i: int in 3:
			EstadoJuego.recoger_fragmento()
		for i: int in 6:
			EstadoJuego.registrar_moneda()
		for i: int in 3:
			EstadoJuego.registrar_enemigo_derrotado()
	var instancia: Node = (load(ESCENAS[pantalla]) as PackedScene).instantiate()
	get_tree().root.add_child.call_deferred(instancia)
	await get_tree().create_timer(0.5).timeout
	if pantalla == "opciones":
		(instancia as MenuPrincipal)._on_boton_opciones_pressed()
	elif pantalla == "pausa":
		(instancia.get_node("MenuPausa") as MenuPausa).pausar()
	await get_tree().create_timer(1.5).timeout
	await RenderingServer.frame_post_draw
	var imagen: Image = get_viewport().get_texture().get_image()
	imagen.resize(imagen.get_width() * 4, imagen.get_height() * 4, Image.INTERPOLATE_NEAREST)
	imagen.save_png(salida)
	DirAccess.remove_absolute("user://captura_manual.cfg")
	print("Captura guardada: ", salida)
	get_tree().quit()
