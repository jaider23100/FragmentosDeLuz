extends GutTest
## Pruebas de los buses de audio Master, Musica y SFX (HU-27).

var _volumen_musica: float
var _volumen_sfx: float


func before_each() -> void:
	_volumen_musica = GestorAudio.obtener_volumen("Musica")
	_volumen_sfx = GestorAudio.obtener_volumen("SFX")


func after_each() -> void:
	GestorAudio.aplicar_volumen("Musica", _volumen_musica)
	GestorAudio.aplicar_volumen("SFX", _volumen_sfx)


func test_existen_los_buses_musica_y_sfx_y_envian_a_master() -> void:
	for bus: String in ["Musica", "SFX"]:
		var indice: int = AudioServer.get_bus_index(bus)
		assert_gt(indice, 0, "HU-27: existe el bus %s" % bus)
		assert_eq(AudioServer.get_bus_send(indice), &"Master", "HU-27: %s envía a Master" % bus)


func test_el_volumen_lineal_se_convierte_a_decibelios() -> void:
	GestorAudio.aplicar_volumen("SFX", 0.5)
	var indice: int = AudioServer.get_bus_index("SFX")
	assert_almost_eq(AudioServer.get_bus_volume_db(indice), linear_to_db(0.5), 0.01,
		"HU-27: 0,5 lineal se aplica como linear_to_db(0,5), unos -6 dB")
	assert_almost_eq(GestorAudio.obtener_volumen("SFX"), 0.5, 0.01, "HU-27: se lee de vuelta como 0,5")


func test_los_efectos_suenan_por_el_bus_sfx() -> void:
	var canales: Array[Node] = GestorAudio.get_children().filter(
		func(nodo: Node) -> bool: return nodo is AudioStreamPlayer and (nodo as AudioStreamPlayer).bus == &"SFX")
	assert_eq(canales.size(), GestorAudio.CANALES_EFECTOS, "HU-27: los 6 canales de efectos usan el bus SFX")
