extends Node
## Guarda y carga la partida en user://partida.cfg (autoload GestorGuardado, RF-19, RNF-08, HU-30).
##
## Formato 2 (ConfigFile): progreso (nivel desbloqueado), las cinco mejores puntuaciones y el volumen
## de los buses Musica y SFX. Si el archivo no existe, está dañado o tiene una versión desconocida,
## usa los valores por defecto sin fallar. Si solo existe el user://config.cfg del parcial (formato 1),
## lo migra: conserva el récord y el volumen. Debe cargarse antes que GestorAudio, que toma de aquí
## el volumen inicial.

const RUTA: String = "user://partida.cfg"
## Archivo de la versión 1.0.0 del juego; se lee una sola vez para migrarlo.
const RUTA_ANTERIOR: String = "user://config.cfg"
const VERSION_FORMATO: int = 2
const VOLUMEN_POR_DEFECTO: float = 0.8
## Puntuaciones que guarda la tabla local (RN-11).
const MAX_PUNTUACIONES: int = 5
## Cantidad de niveles del juego; el desbloqueo nunca pasa de aquí.
const TOTAL_NIVELES: int = 3

## Mejores puntuaciones, de mayor a menor (máximo [constant MAX_PUNTUACIONES]).
var puntuaciones: Array[int] = []
## Nivel más alto que el jugador puede elegir (1 a [constant TOTAL_NIVELES]).
var nivel_desbloqueado: int = 1
var volumen_musica: float = VOLUMEN_POR_DEFECTO
var volumen_efectos: float = VOLUMEN_POR_DEFECTO
## Archivo en uso; las pruebas lo cambian para no tocar el guardado real.
var ruta: String = RUTA
## Archivo de la versión anterior que se intenta migrar; las pruebas también lo cambian.
var ruta_anterior: String = RUTA_ANTERIOR

## Mejor puntuación guardada, o 0 si la tabla está vacía (RN-09).
var mejor_puntaje: int:
	get:
		return puntuaciones[0] if not puntuaciones.is_empty() else 0


func _ready() -> void:
	cargar()


## Lee el archivo de [member ruta]. Si no existe, intenta migrar el de [member ruta_anterior].
## Ante cualquier problema deja los valores por defecto (RNF-08).
func cargar() -> void:
	_restablecer()
	var archivo := ConfigFile.new()
	var error: Error = archivo.load(ruta)
	if error == ERR_FILE_NOT_FOUND:
		if _migrar_desde(ruta_anterior):
			guardar()
		return
	if error != OK:
		push_warning("Archivo de guardado dañado (%s); se usan valores por defecto." % error_string(error))
		return
	_leer(archivo)


## Escribe los valores actuales en [member ruta]; si falla, avisa y el juego sigue con los valores en memoria.
func guardar() -> Error:
	var archivo := ConfigFile.new()
	archivo.set_value("meta", "version", VERSION_FORMATO)
	archivo.set_value("progreso", "nivel_desbloqueado", nivel_desbloqueado)
	archivo.set_value("puntuaciones", "mejores", puntuaciones)
	archivo.set_value("audio", "volumen_musica", volumen_musica)
	archivo.set_value("audio", "volumen_efectos", volumen_efectos)
	var error: Error = archivo.save(ruta)
	if error != OK:
		push_warning("No se pudo guardar la partida: %s" % error_string(error))
	return error


## Agrega [param puntaje] a la tabla si cabe entre los cinco mejores y guarda (RN-09, RN-11).
## Devuelve true si es un nuevo mejor puntaje (estrictamente mayor que el anterior).
func registrar_puntaje(puntaje: int) -> bool:
	if puntaje <= 0:
		return false
	var es_record: bool = puntaje > mejor_puntaje
	if puntuaciones.size() < MAX_PUNTUACIONES or puntaje > puntuaciones[-1]:
		puntuaciones.append(puntaje)
		puntuaciones.sort()
		puntuaciones.reverse()
		puntuaciones.resize(mini(puntuaciones.size(), MAX_PUNTUACIONES))
		guardar()
	return es_record


## Desbloquea hasta el nivel [param numero] (nunca retrocede ni pasa de [constant TOTAL_NIVELES]) y guarda.
func desbloquear_nivel(numero: int) -> void:
	var nuevo: int = clampi(numero, 1, TOTAL_NIVELES)
	if nuevo <= nivel_desbloqueado:
		return
	nivel_desbloqueado = nuevo
	guardar()


## Guarda el volumen de música y efectos (0 a 1), ajustado al rango válido.
func guardar_volumen(musica: float, efectos: float) -> void:
	volumen_musica = clampf(musica, 0.0, 1.0)
	volumen_efectos = clampf(efectos, 0.0, 1.0)
	guardar()


func _leer(archivo: ConfigFile) -> void:
	match archivo.get_value("meta", "version", 0):
		VERSION_FORMATO:
			var nivel: Variant = archivo.get_value("progreso", "nivel_desbloqueado", 1)
			if nivel is int:
				nivel_desbloqueado = clampi(nivel as int, 1, TOTAL_NIVELES)
			var lista: Variant = archivo.get_value("puntuaciones", "mejores", [])
			if lista is Array:
				_cargar_puntuaciones(lista as Array)
		1:
			_leer_formato_1(archivo)
		_:
			return
	volumen_musica = _leer_volumen(archivo, "volumen_musica")
	volumen_efectos = _leer_volumen(archivo, "volumen_efectos")


## Formato 1 (versión 1.0.0): un solo mejor puntaje en [progreso] mejor_puntaje.
func _leer_formato_1(archivo: ConfigFile) -> void:
	var puntaje: Variant = archivo.get_value("progreso", "mejor_puntaje", 0)
	if puntaje is int and (puntaje as int) > 0:
		puntuaciones.assign([puntaje])


func _migrar_desde(ruta_vieja: String) -> bool:
	if ruta_vieja.is_empty() or not FileAccess.file_exists(ruta_vieja):
		return false
	var archivo := ConfigFile.new()
	if archivo.load(ruta_vieja) != OK or archivo.get_value("meta", "version", 0) != 1:
		return false
	_leer(archivo)
	return true


## Copia solo los enteros positivos, ordenados de mayor a menor y sin pasar de cinco.
func _cargar_puntuaciones(lista: Array) -> void:
	for valor: Variant in lista:
		if valor is int and (valor as int) > 0:
			puntuaciones.append(valor as int)
	puntuaciones.sort()
	puntuaciones.reverse()
	puntuaciones.resize(mini(puntuaciones.size(), MAX_PUNTUACIONES))


func _leer_volumen(archivo: ConfigFile, clave: String) -> float:
	var valor: Variant = archivo.get_value("audio", clave, VOLUMEN_POR_DEFECTO)
	if valor is float or valor is int:
		return clampf(float(valor), 0.0, 1.0)
	return VOLUMEN_POR_DEFECTO


func _restablecer() -> void:
	puntuaciones.clear()
	nivel_desbloqueado = 1
	volumen_musica = VOLUMEN_POR_DEFECTO
	volumen_efectos = VOLUMEN_POR_DEFECTO
