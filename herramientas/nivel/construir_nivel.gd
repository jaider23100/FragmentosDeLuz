extends Node
## Construye la escena de un nivel a partir de su archivo de datos (datos_bosque.gd, datos_cuevas.gd):
## tileset con colisiones, terreno, fondo y todas las instancias.
##
## Los objetos cuya escena todavía no existe se omiten, así que se puede volver a ejecutar
## cuando el equipo agregue escenas nuevas (murciélagos, carteles, santuario).
## Uso: godot --headless --path . res://herramientas/nivel/construir_nivel.tscn -- <bosque|cuevas>

const RUTA_TILESET: String = "res://assets/sprites/tileset/tileset_bosque.tres"
const TEXTURA_TILESET: String = "res://assets/sprites/tileset/tileset_bosque_marchito.png"
const TAMANO_TILE: int = 16
const ANCHO_CAPA_FONDO: float = 640.0
const Y_CAPA_FONDO: float = 220.0

const PASTO: Vector2i = Vector2i(0, 0)
const TIERRA: Vector2i = Vector2i(0, 1)
const PIEDRA_SUPERIOR: Vector2i = Vector2i(2, 0)
const PIEDRA: Vector2i = Vector2i(2, 1)
const DECORACION: Array[Vector2i] = [Vector2i(0, 3), Vector2i(0, 4), Vector2i(0, 5), Vector2i(1, 5)]

## Archivo de datos del nivel que se construye (se elige con el argumento: bosque o cuevas).
var D: GDScript = null


func _ready() -> void:
	var argumentos: PackedStringArray = OS.get_cmdline_user_args()
	var nombre_datos: String = argumentos[0] if argumentos.size() > 0 else "bosque"
	D = load("res://herramientas/nivel/datos_%s.gd" % nombre_datos)
	var tileset: TileSet = _crear_tileset()
	var raiz := Node2D.new()
	raiz.name = D.NOMBRE_RAIZ
	raiz.set_script(load(D.SCRIPT_NIVEL))
	for propiedad: String in D.PROPIEDADES_NIVEL:
		raiz.set(propiedad, D.PROPIEDADES_NIVEL[propiedad])

	var fondo := ColorRect.new()
	fondo.name = "Fondo"
	fondo.color = D.COLOR_FONDO
	fondo.z_index = -10
	fondo.position = Vector2(-200, -200)
	# Los niveles verticales (la torre) definen ALTO_PX; los demás miden 440 px de alto.
	var alto_px: int = D.get_script_constant_map().get("ALTO_PX", 440)
	fondo.size = Vector2(D.ANCHO_TILES * TAMANO_TILE + 400, maxi(900, alto_px + 460))
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_agregar(raiz, raiz, fondo)
	_agregar_paralaje(raiz)

	var decoracion := TileMapLayer.new()
	decoracion.name = "Decoracion"
	decoracion.tile_set = tileset
	decoracion.z_index = -5
	decoracion.modulate = Color(0.8, 0.85, 0.82)
	_agregar(raiz, raiz, decoracion)
	_pintar_decoracion(decoracion)

	var terreno := TileMapLayer.new()
	terreno.name = "Terreno"
	terreno.tile_set = tileset
	_agregar(raiz, raiz, terreno)
	_pintar_terreno(terreno)

	for nombre: String in ["Enemigos", "Objetos"]:
		var grupo := Node2D.new()
		grupo.name = nombre
		_agregar(raiz, raiz, grupo)
	var marcador := Marker2D.new()
	marcador.name = "PosicionInicio"
	marcador.position = D.INICIO
	_agregar(raiz, raiz, marcador)

	for datos: Array in D.INSTANCIAS:
		_instanciar(raiz, datos[0], datos[1], datos[2], datos[3], datos[4])
	for i: int in D.MONEDAS.size():
		_instanciar(raiz, "res://scenes/objetos/moneda.tscn", "Objetos", "Moneda%d" % (i + 1), D.MONEDAS[i], {})

	var escena := PackedScene.new()
	var error: Error = escena.pack(raiz)
	if error == OK:
		error = ResourceSaver.save(escena, D.RUTA_NIVEL)
	print("Nivel guardado: ", error_string(error))
	raiz.free()
	get_tree().quit()


func _crear_tileset() -> TileSet:
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TAMANO_TILE, TAMANO_TILE)
	tileset.add_physics_layer()
	tileset.set_physics_layer_collision_layer(0, 1)
	tileset.set_physics_layer_collision_mask(0, 0)
	var fuente := TileSetAtlasSource.new()
	fuente.texture = load(TEXTURA_TILESET)
	fuente.texture_region_size = Vector2i(TAMANO_TILE, TAMANO_TILE)
	tileset.add_source(fuente, 0)
	var mitad: float = TAMANO_TILE / 2.0
	var cuadrado := PackedVector2Array([Vector2(-mitad, -mitad), Vector2(mitad, -mitad), Vector2(mitad, mitad), Vector2(-mitad, mitad)])
	for coordenada: Vector2i in [PASTO, TIERRA, PIEDRA_SUPERIOR, PIEDRA]:
		fuente.create_tile(coordenada)
		var datos: TileData = fuente.get_tile_data(coordenada, 0)
		datos.add_collision_polygon(0)
		datos.set_collision_polygon_points(0, 0, cuadrado)
	for coordenada: Vector2i in DECORACION:
		fuente.create_tile(coordenada)
	ResourceSaver.save(tileset, RUTA_TILESET)
	return load(RUTA_TILESET)


func _agregar_paralaje(raiz: Node) -> void:
	for i: int in D.CAPAS_FONDO.size():
		var datos: Array = D.CAPAS_FONDO[i]
		if not ResourceLoader.exists(datos[0]):
			print("  (omitida, falta la textura) ", datos[0])
			continue
		var capa := Parallax2D.new()
		capa.name = "FondoCapa%d" % (i + 1)
		capa.scroll_scale = Vector2(datos[1], 1.0)
		capa.repeat_size = Vector2(ANCHO_CAPA_FONDO, 0.0)
		capa.repeat_times = 2
		capa.z_index = datos[2]
		_agregar(raiz, raiz, capa)
		var imagen := Sprite2D.new()
		imagen.name = "Imagen"
		imagen.texture = load(datos[0])
		imagen.centered = false
		imagen.position = Vector2(0.0, Y_CAPA_FONDO)
		_agregar(raiz, capa, imagen)


func _pintar_terreno(capa: TileMapLayer) -> void:
	for bloque: Array in D.TERRENO:
		var superior: Vector2i = PIEDRA_SUPERIOR if bloque[4] == "piedra" else PASTO
		var relleno: Vector2i = PIEDRA if bloque[4] == "piedra" else TIERRA
		if bloque[4] == "tierra":
			superior = TIERRA
		for x: int in range(bloque[0], bloque[1] + 1):
			for y: int in range(bloque[2], bloque[3] + 1):
				capa.set_cell(Vector2i(x, y), 0, superior if y == bloque[2] else relleno)


func _pintar_decoracion(capa: TileMapLayer) -> void:
	for base: Vector2i in D.ARBOLES:
		for i: int in 3:
			capa.set_cell(base + Vector2i(0, i - 3), 0, DECORACION[i])
	for base: Vector2i in D.ARBUSTOS:
		capa.set_cell(base + Vector2i(0, -1), 0, DECORACION[3])


func _instanciar(raiz: Node, ruta: String, padre: String, nombre: String, posicion: Vector2, propiedades: Dictionary) -> void:
	if not ResourceLoader.exists(ruta):
		print("  (omitido, aún no existe) ", ruta)
		return
	var nodo: Node = (load(ruta) as PackedScene).instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)
	nodo.name = nombre
	if nodo is Node2D:
		(nodo as Node2D).position = posicion
	for clave: String in propiedades:
		var valor: Variant = propiedades[clave]
		if valor is String and D.TEXTOS_CARTELES.has(valor):
			valor = D.TEXTOS_CARTELES[valor]
		nodo.set(clave, valor)
	_agregar(raiz, raiz.get_node(padre), nodo)


func _agregar(raiz: Node, padre: Node, nodo: Node) -> void:
	padre.add_child(nodo)
	nodo.owner = raiz
