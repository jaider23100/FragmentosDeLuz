extends Node
## Estado global de la partida y reglas de negocio RN-01 a RN-10 y RN-13 (autoload EstadoJuego).
##
## Cada nivel define cuántos objetivos tiene (5 fragmentos en el bosque, 3 lámparas en las cuevas)
## con [method iniciar_nivel]. Los puntos se acumulan en la campaña: al completar un nivel su puntaje
## final queda guardado en [member puntos_campana] y el siguiente nivel empieza desde ahí (RN-13).
##
## Las escenas llaman a sus métodos y escuchan sus señales; este script nunca
## referencia escenas, para poder probarlo con GUT de forma aislada.

signal corazones_cambiados(corazones: int)
signal puntos_cambiados(puntos: int)
signal fragmentos_cambiados(fragmentos: int)
signal jugador_murio
signal nivel_completado(puntaje_final: int)
signal fase_cambiada(fase: Fase)

enum Fase { MENU, JUGANDO, PAUSA, VICTORIA, DERROTA }

const MAX_CORAZONES: int = 3
const TOTAL_FRAGMENTOS: int = 5
const PUNTOS_FRAGMENTO: int = 100
const PUNTOS_MONEDA: int = 10
const PUNTOS_ENEMIGO: int = 50
const BONO_CORAZON: int = 100
const DURACION_INVULNERABILIDAD: float = 1.0

var corazones: int = MAX_CORAZONES
var puntos: int = 0
var fragmentos: int = 0
var tiempo_invulnerable: float = 0.0
var posicion_checkpoint: Vector2 = Vector2.ZERO
var hay_checkpoint: bool = false
var fase: Fase = Fase.MENU
## Objetivos que pide el nivel actual para ganar (fragmentos, lámparas…).
var total_objetivos: int = TOTAL_FRAGMENTOS
## Nombre en singular del objetivo del nivel, para los mensajes («fragmento», «lámpara»).
var nombre_objetivo: String = "fragmento"
## Puntaje acumulado al terminar el último nivel completado de la campaña (RN-13).
var puntos_campana: int = 0


func _process(delta: float) -> void:
	avanzar_tiempo(delta)


## Partida nueva: 0 puntos de campaña y el nivel con sus valores por defecto (RN-10).
func reiniciar() -> void:
	puntos_campana = 0
	iniciar_nivel(TOTAL_FRAGMENTOS, "fragmento")


## Empieza (o reintenta) un nivel: 3 corazones, 0 objetivos, sin checkpoint y los puntos de la
## campaña acumulados hasta el nivel anterior (RN-10, RN-13).
func iniciar_nivel(objetivos: int, nombre: String = "fragmento") -> void:
	total_objetivos = maxi(objetivos, 1)
	nombre_objetivo = nombre
	corazones = MAX_CORAZONES
	puntos = puntos_campana
	fragmentos = 0
	tiempo_invulnerable = 0.0
	posicion_checkpoint = Vector2.ZERO
	hay_checkpoint = false
	corazones_cambiados.emit(corazones)
	puntos_cambiados.emit(puntos)
	fragmentos_cambiados.emit(fragmentos)


## Resta un corazón y activa la invulnerabilidad (RN-01, RN-02).
## Con [param forzar] en true ignora la invulnerabilidad (caída al vacío, RN-03).
## Devuelve true si el daño se aplicó.
func recibir_dano(forzar: bool = false) -> bool:
	if corazones <= 0:
		return false
	if esta_invulnerable() and not forzar:
		return false
	corazones -= 1
	tiempo_invulnerable = DURACION_INVULNERABILIDAD
	corazones_cambiados.emit(corazones)
	if corazones == 0:
		cambiar_fase(Fase.DERROTA)
		jugador_murio.emit()
	return true


## Devuelve true mientras dura la invulnerabilidad posterior a un daño.
func esta_invulnerable() -> bool:
	return tiempo_invulnerable > 0.0


## Descuenta [param delta] segundos de la invulnerabilidad restante.
func avanzar_tiempo(delta: float) -> void:
	tiempo_invulnerable = maxf(tiempo_invulnerable - delta, 0.0)


## Suma un fragmento (máximo 5) y sus puntos (RN-04).
func recoger_fragmento() -> void:
	fragmentos = mini(fragmentos + 1, total_objetivos)
	fragmentos_cambiados.emit(fragmentos)
	_sumar_puntos(PUNTOS_FRAGMENTO)


## Suma los puntos de una moneda (RN-04).
func registrar_moneda() -> void:
	_sumar_puntos(PUNTOS_MONEDA)


## Suma los puntos de un enemigo derrotado (RN-04).
func registrar_enemigo_derrotado() -> void:
	_sumar_puntos(PUNTOS_ENEMIGO)


## Guarda [param pos] como punto de reaparición (RN-03).
func activar_checkpoint(pos: Vector2) -> void:
	posicion_checkpoint = pos
	hay_checkpoint = true


## Devuelve el último checkpoint activado o [param inicio] si no hay ninguno (RN-03).
func obtener_punto_reaparicion(inicio: Vector2) -> Vector2:
	return posicion_checkpoint if hay_checkpoint else inicio


## Devuelve true si el jugador tiene los 5 fragmentos (RN-06).
func puede_ganar() -> bool:
	return fragmentos >= total_objetivos


## Texto que muestra el santuario cuando faltan fragmentos, con singular y plural (RN-06).
func mensaje_faltantes() -> String:
	var faltan: int = total_objetivos - fragmentos
	if faltan == 1:
		return "Falta 1 %s" % nombre_objetivo
	return "Faltan %d %ss" % [faltan, nombre_objetivo]


## Puntos acumulados más 100 por cada corazón restante (RN-08).
func calcular_puntaje_final() -> int:
	return puntos + corazones * BONO_CORAZON


## Termina el nivel con victoria si hay 5 fragmentos (RN-06, RN-08).
## Devuelve el puntaje final, o -1 si todavía faltan fragmentos.
func completar_nivel() -> int:
	if not puede_ganar():
		return -1
	var puntaje_final: int = calcular_puntaje_final()
	puntos_campana = puntaje_final
	cambiar_fase(Fase.VICTORIA)
	nivel_completado.emit(puntaje_final)
	return puntaje_final


## Cambia la fase del ciclo del juego y avisa con [signal fase_cambiada].
func cambiar_fase(nueva: Fase) -> void:
	if fase == nueva:
		return
	fase = nueva
	fase_cambiada.emit(fase)


func _sumar_puntos(cantidad: int) -> void:
	puntos += cantidad
	puntos_cambiados.emit(puntos)
