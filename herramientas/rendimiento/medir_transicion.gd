extends Node
## Medición E2 (HU-44): transición real al nivel 3 con GestorEscenas.cambiar_escena, en un arranque en
## frío (un proceso de Godot por medición). V-Sync desactivada y sin límite de FPS.
## Registra el peor cuadro durante la transición (el tirón que ve el jugador), la duración total del
## fundido y los FPS de los 3 s siguientes.
## Uso: godot --path . res://herramientas/rendimiento/medir_transicion.tscn -- <etiqueta>

const TORRE: String = "res://scenes/niveles/nivel_torre.tscn"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var etiqueta: String = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "x"
	await get_tree().process_frame
	get_tree().current_scene = null
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	GestorGuardado.ruta = "user://medicion.cfg"
	GestorGuardado.ruta_anterior = ""
	GestorGuardado.cargar()
	await get_tree().create_timer(0.5, true).timeout
	var inicio: int = Time.get_ticks_usec()
	GestorEscenas.cambiar_escena(TORRE)
	var anterior: int = inicio
	var peor: float = 0.0
	while GestorEscenas.en_transicion:
		await get_tree().process_frame
		var ahora: int = Time.get_ticks_usec()
		peor = maxf(peor, (ahora - anterior) / 1000.0)
		anterior = ahora
	var duracion: float = (Time.get_ticks_usec() - inicio) / 1000.0
	var cuadros: int = 0
	var t0: int = Time.get_ticks_usec()
	while Time.get_ticks_usec() - t0 < 3_000_000:
		EstadoJuego.tiempo_invulnerable = 999.0
		await get_tree().process_frame
		cuadros += 1
	print("MEDIDA %s E2 transición al nivel 3: peor cuadro %.1f ms | duración del fundido %.0f ms | FPS prom 3 s después %.1f" % [
		etiqueta, peor, duracion, cuadros / 3.0])
	DirAccess.remove_absolute("user://medicion.cfg")
	get_tree().quit()
