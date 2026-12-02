extends Node
## Medición de rendimiento del parcial final (HU-44, RNF-01, hallazgo G2-03): escenario E1 (sala del jefe)
## y la carga directa del nivel 3. La transición real (E2) se mide con medir_transicion.gd.
##
## V-Sync desactivada y sin límite de FPS. Tres mediciones de cada uno:
##   E1: sala de Morvak (nivel 3) en combate, con orbes en pantalla, durante 20 s.
##   Carga directa: tiempo de cargar e instanciar el nivel 3 y FPS de los 3 s siguientes (referencia).
## Lee los mismos monitores del panel Depurador › Monitores (Performance) y el tiempo de render del viewport.
## Uso: godot --path . res://herramientas/rendimiento/medir_rendimiento.tscn -- <etiqueta antes|despues>

const TORRE: String = "res://scenes/niveles/nivel_torre.tscn"
const DURACION_E1: float = 20.0

var _etiqueta: String = "antes"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_etiqueta = OS.get_cmdline_user_args()[0] if OS.get_cmdline_user_args().size() > 0 else "antes"
	await get_tree().process_frame
	get_tree().current_scene = null
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	GestorGuardado.ruta = "user://medicion.cfg"
	GestorGuardado.ruta_anterior = ""
	GestorGuardado.cargar()
	print("MEDIDA equipo: %s | %s | V-Sync: %s" % [OS.get_processor_name(), RenderingServer.get_video_adapter_name(),
		"desactivada" if DisplayServer.window_get_vsync_mode() == DisplayServer.VSYNC_DISABLED else "activa"])
	for i: int in 3:
		await _e1(i + 1)
	for i: int in 3:
		await _e2(i + 1)
	DirAccess.remove_absolute("user://medicion.cfg")
	get_tree().quit()


func _e1(n: int) -> void:
	var nivel: Node = (load(TORRE) as PackedScene).instantiate()
	get_tree().root.add_child(nivel)
	await _esperar(0.5)
	var caballero: Caballero = nivel.get_node("Caballero")
	var morvak: Morvak = nivel.get_node("Enemigos/Morvak")
	caballero.reaparecer(Vector2(200, 566))
	caballero.get_node("Camera2D").reset_smoothing()
	morvak.iniciar_combate()
	morvak.fase = 3  # el escenario de mayor carga: tres orbes por ataque
	await _esperar(1.0)
	var datos: Dictionary = await _muestrear(DURACION_E1, func() -> void: EstadoJuego.tiempo_invulnerable = 999.0)
	print("MEDIDA %s E1.%d sala de Morvak: FPS prom %.1f | FPS mín %.1f | proceso %.2f ms | física %.2f ms | render CPU %.2f ms | render GPU %.2f ms | nodos %d" % [
		_etiqueta, n, datos.prom, datos.min, datos.proceso, datos.fisica, datos.cpu, datos.gpu, datos.nodos])
	nivel.queue_free()
	await _esperar(0.5)


func _e2(n: int) -> void:
	var t0: int = Time.get_ticks_usec()
	var escena: PackedScene = ResourceLoader.load(TORRE, "", ResourceLoader.CACHE_MODE_IGNORE) as PackedScene
	var nivel: Node = escena.instantiate()
	get_tree().root.add_child(nivel)
	await get_tree().process_frame
	var carga_ms: float = (Time.get_ticks_usec() - t0) / 1000.0
	var datos: Dictionary = await _muestrear(3.0, func() -> void: EstadoJuego.tiempo_invulnerable = 999.0)
	print("MEDIDA %s carga directa %d del nivel 3: %.1f ms | FPS prom 3 s %.1f | FPS mín %.1f | proceso %.2f ms" % [
		_etiqueta, n, carga_ms, datos.prom, datos.min, datos.proceso])
	nivel.queue_free()
	await _esperar(0.5)


## Mide durante [param segundos]: FPS promedio y mínimo (por cuadro) y promedios de los monitores.
func _muestrear(segundos: float, cada_cuadro: Callable) -> Dictionary:
	var cuadros: int = 0
	var peor: float = 0.0
	var suma_proceso: float = 0.0
	var suma_fisica: float = 0.0
	var suma_cpu: float = 0.0
	var suma_gpu: float = 0.0
	var vp: RID = get_viewport().get_viewport_rid()
	var inicio: int = Time.get_ticks_usec()
	var anterior: int = inicio
	while Time.get_ticks_usec() - inicio < int(segundos * 1_000_000.0):
		cada_cuadro.call()
		await get_tree().process_frame
		var ahora: int = Time.get_ticks_usec()
		peor = maxf(peor, (ahora - anterior) / 1000.0)
		anterior = ahora
		cuadros += 1
		suma_proceso += Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		suma_fisica += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0
		suma_cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp)
		suma_gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
	var total_s: float = (Time.get_ticks_usec() - inicio) / 1_000_000.0
	return {
		"prom": cuadros / total_s, "min": 1000.0 / maxf(peor, 0.001),
		"proceso": suma_proceso / cuadros, "fisica": suma_fisica / cuadros,
		"cpu": suma_cpu / cuadros, "gpu": suma_gpu / cuadros,
		"nodos": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
	}


func _esperar(segundos: float) -> void:
	await get_tree().create_timer(segundos, true).timeout
