extends RefCounted
## Datos del nivel 3 · Torre de Morvak para herramientas/nivel/construir_nivel.gd (HU-41).
##
## Nivel vertical de 640 x 1600 px que se recorre de abajo hacia arriba:
## (1) base de la torre con una corriente de viento; (2) escalera de losas que se derrumban;
## (3) plataforma móvil vertical junto a un murciélago; (4) segunda escalera de losas y segunda
## corriente que sube por un hueco del piso de la sala; (5) sala de Morvak con estandarte a la entrada.
## Dificultad por tramo: 3, 4, 4, 3 (antesala), 5 (jefe).

const RUTA_NIVEL: String = "res://scenes/niveles/nivel_torre.tscn"
const NOMBRE_RAIZ: String = "NivelTorre"
const SCRIPT_NIVEL: String = "res://scripts/niveles/nivel_torre.gd"
const ALTO_PX: int = 1600
## Propiedades exportadas del script del nivel que cambian respecto de los valores por defecto.
const PROPIEDADES_NIVEL: Dictionary = {
	"total_objetivos": 1,
	"nombre_objetivo": "Morvak",
	"color_oscuridad": Color(0.6, 0.52, 0.72),
	"limites_camara": Rect2i(0, 0, 640, 1600),
	"limite_caida_y": 1700.0,
}
const ANCHO_TILES: int = 40
const COLOR_FONDO: Color = Color(0.12, 0.08, 0.16)
## La torre no tiene fondo con paralaje: es un espacio cerrado de piedra.
const CAPAS_FONDO: Array = []

## Terreno: [columna inicial, columna final, fila superior, fila inferior, estilo]
const TERRENO: Array = [
	[0, 39, 97, 99, "piedra"],      # base de la torre (y = 1552)
	[22, 35, 83, 83, "piedra"],     # repisa 1, a la izquierda de la primera corriente (y = 1328)
	[1, 6, 74, 74, "piedra"],       # repisa 2, al final de la primera escalera de losas (y = 1184)
	[6, 18, 58, 58, "piedra"],      # repisa 3, junto al punto más alto de la plataforma vertical (y = 928)
	[31, 39, 50, 50, "piedra"],     # repisa 4, base de la segunda corriente (y = 800)
	[0, 33, 36, 37, "piedra"],      # piso de la sala de Morvak (y = 576); a la derecha sube la corriente
	[36, 39, 36, 37, "piedra"],     # piso de la sala, a la derecha de la corriente
	[0, 39, 0, 1, "piedra"],        # techo de la torre
	[-1, -1, 0, 99, "piedra"],      # pared izquierda
	[40, 40, 0, 99, "piedra"],      # pared derecha
]
const ARBOLES: Array[Vector2i] = []
const ARBUSTOS: Array[Vector2i] = []

const INICIO: Vector2 = Vector2(40, 1544)
## Instancias: [ruta de la escena, nodo padre, nombre, posición, propiedades]
const INSTANCIAS: Array = [
	["res://scenes/enemigos/slime.tscn", "Enemigos", "Slime1", Vector2(300, 1548), {}],
	["res://scenes/enemigos/murcielago.tscn", "Enemigos", "Murcielago1", Vector2(300, 1040), {}],
	["res://scenes/enemigos/murcielago.tscn", "Enemigos", "Murcielago2", Vector2(420, 760), {}],
	["res://scenes/enemigos/morvak.tscn", "Enemigos", "Morvak", Vector2(300, 556), {"rango_activacion": 260.0}],
	["res://scenes/objetos/viento.tscn", "Objetos", "Viento1", Vector2(600, 1552), {"tamano": Vector2(40, 232)}],
	["res://scenes/objetos/viento.tscn", "Objetos", "Viento2", Vector2(560, 800), {"tamano": Vector2(40, 232)}],
	["res://scenes/objetos/plataforma_derrumbe.tscn", "Objetos", "Losa1", Vector2(320, 1296), {}],
	["res://scenes/objetos/plataforma_derrumbe.tscn", "Objetos", "Losa2", Vector2(265, 1264), {}],
	["res://scenes/objetos/plataforma_derrumbe.tscn", "Objetos", "Losa3", Vector2(190, 1232), {}],
	["res://scenes/objetos/plataforma_derrumbe.tscn", "Objetos", "Losa4", Vector2(135, 1200), {}],
	["res://scenes/objetos/plataforma_derrumbe.tscn", "Objetos", "Losa5", Vector2(360, 896), {}],
	["res://scenes/objetos/plataforma_derrumbe.tscn", "Objetos", "Losa6", Vector2(420, 864), {}],
	["res://scenes/objetos/plataforma_derrumbe.tscn", "Objetos", "Losa7", Vector2(480, 832), {}],
	["res://scenes/objetos/plataforma_movil.tscn", "Objetos", "PlataformaVertical", Vector2(60, 1150), {"recorrido": Vector2(0, -210), "duracion": 3.0}],
	["res://scenes/objetos/checkpoint.tscn", "Objetos", "Checkpoint1", Vector2(30, 1177), {}],
	["res://scenes/objetos/checkpoint.tscn", "Objetos", "Checkpoint2", Vector2(80, 569), {}],
	["res://scenes/objetos/cartel.tscn", "Objetos", "Cartel1", Vector2(80, 1552), {"texto": "CARTEL_1"}],
	["res://scenes/objetos/cartel.tscn", "Objetos", "Cartel2", Vector2(40, 576), {"texto": "CARTEL_2"}],
	["res://scenes/jugador/caballero.tscn", ".", "Caballero", INICIO, {}],
	["res://scenes/ui/hud.tscn", ".", "Hud", Vector2.ZERO, {}],
	["res://scenes/ui/menu_pausa.tscn", ".", "MenuPausa", Vector2.ZERO, {}],
]
const MONEDAS: Array[Vector2] = [
	Vector2(200, 1530), Vector2(220, 1530), Vector2(600, 1450), Vector2(600, 1410),
	Vector2(320, 1276), Vector2(190, 1212), Vector2(60, 1060), Vector2(60, 1000),
	Vector2(360, 876), Vector2(480, 812), Vector2(560, 700), Vector2(560, 640),
]
## Textos de los carteles de piedra del nivel 3.
const TEXTOS_CARTELES: Dictionary = {
	"CARTEL_1": "Guardián: Morvak espera en lo alto de la torre. Las losas agrietadas se rompen al pisarlas: no te detengas.",
	"CARTEL_2": "Morvak solo baja la guardia después de atacar. Esquiva sus orbes y golpéalo entonces.",
}
