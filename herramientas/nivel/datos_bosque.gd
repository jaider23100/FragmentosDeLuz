extends RefCounted
## Datos del nivel 1 · Bosque Marchito para herramientas/nivel/construir_nivel.gd.

const RUTA_NIVEL: String = "res://scenes/niveles/nivel_bosque.tscn"
const NOMBRE_RAIZ: String = "NivelBosque"
const SCRIPT_NIVEL: String = "res://scripts/niveles/nivel_bosque.gd"
## Propiedades exportadas del script del nivel que cambian respecto de los valores por defecto.
const PROPIEDADES_NIVEL: Dictionary = {}
const ANCHO_TILES: int = 240
const COLOR_FONDO: Color = Color(0.18, 0.231, 0.196)
## Capas del fondo con paralaje (herramientas/arte/generar_fondos.py): [archivo, velocidad horizontal, z_index].
## Una velocidad menor hace que la capa se vea más lejos. Cada tira mide 640 x 220 y su borde inferior
## queda en y = 440, el borde de abajo de la cámara.
const CAPAS_FONDO: Array = [
	["res://assets/sprites/fondo/fondo_lejano.png", 0.15, -9],
	["res://assets/sprites/fondo/fondo_medio.png", 0.35, -8],
	["res://assets/sprites/fondo/fondo_cercano.png", 0.6, -7],
]

## Terreno: [columna inicial, columna final, fila superior, fila inferior, estilo]
const TERRENO: Array = [
	[0, 47, 25, 29, "pasto"],       # zona 1
	[48, 50, 27, 29, "tierra"],     # fondo del foso con púas (zona 2): 2 bloques de hondo, se sale con un salto simple (PT-01)
	[51, 199, 25, 29, "pasto"],     # zonas 2 a 4 y comienzo de la 5
	[208, 239, 25, 29, "pasto"],    # final de la zona 5, después del hueco largo
	[26, 29, 23, 23, "pasto"],      # plataforma del F1
	[69, 71, 21, 21, "pasto"],      # cornisa del F2 (exige doble salto)
	[115, 124, 11, 11, "pasto"],    # plataforma alta de la zona 3 (se llega con el viento)
	[150, 179, 25, 25, "piedra"],   # suelo de las ruinas (zona 4)
	[165, 169, 20, 20, "piedra"],   # cornisa del F4 (exige la roca)
	[-1, -1, 0, 29, "tierra"],      # pared izquierda
	[240, 240, 0, 29, "tierra"],    # pared derecha
]
## Árboles y arbustos de fondo: [columna, fila del suelo]
const ARBOLES: Array[Vector2i] = [Vector2i(5, 25), Vector2i(20, 25), Vector2i(60, 25), Vector2i(95, 25), Vector2i(135, 25), Vector2i(185, 25), Vector2i(225, 25)]
const ARBUSTOS: Array[Vector2i] = [Vector2i(12, 25), Vector2i(40, 25), Vector2i(80, 25), Vector2i(110, 25), Vector2i(190, 25), Vector2i(215, 25)]

const INICIO: Vector2 = Vector2(40, 392)
## Instancias: [ruta de la escena, nodo padre, nombre, posición, propiedades]
const INSTANCIAS: Array = [
	["res://scenes/enemigos/slime.tscn", "Enemigos", "Slime1", Vector2(250, 396), {}],
	["res://scenes/enemigos/slime.tscn", "Enemigos", "Slime2", Vector2(560, 396), {}],
	["res://scenes/enemigos/slime.tscn", "Enemigos", "Slime3", Vector2(1250, 396), {}],
	["res://scenes/enemigos/slime.tscn", "Enemigos", "Slime4", Vector2(2450, 396), {}],
	["res://scenes/enemigos/murcielago.tscn", "Enemigos", "Murcielago1", Vector2(2000, 330), {}],
	["res://scenes/enemigos/murcielago.tscn", "Enemigos", "Murcielago2", Vector2(2700, 300), {}],
	["res://scenes/enemigos/murcielago.tscn", "Enemigos", "Murcielago3", Vector2(3420, 320), {}],
	["res://scenes/objetos/checkpoint.tscn", "Objetos", "Checkpoint1", Vector2(1450, 393), {}],
	["res://scenes/objetos/checkpoint.tscn", "Objetos", "Checkpoint2", Vector2(2950, 393), {}],
	["res://scenes/objetos/fragmento.tscn", "Objetos", "F1", Vector2(448, 356), {}],
	["res://scenes/objetos/fragmento.tscn", "Objetos", "F2", Vector2(1128, 324), {}],
	["res://scenes/objetos/fragmento.tscn", "Objetos", "F3", Vector2(1920, 164), {}],
	["res://scenes/objetos/fragmento.tscn", "Objetos", "F4", Vector2(2680, 308), {}],
	["res://scenes/objetos/fragmento.tscn", "Objetos", "F5", Vector2(3264, 360), {}],
	["res://scenes/objetos/roca.tscn", "Objetos", "Roca", Vector2(2560, 390), {}],
	["res://scenes/objetos/viento.tscn", "Objetos", "Viento", Vector2(1820, 400), {"tamano": Vector2(40, 232)}],
	["res://scenes/objetos/puas.tscn", "Objetos", "Puas1", Vector2(776, 432), {}],
	["res://scenes/objetos/puas.tscn", "Objetos", "Puas2", Vector2(792, 432), {}],
	["res://scenes/objetos/puas.tscn", "Objetos", "Puas3", Vector2(808, 432), {}],
	["res://scenes/objetos/puas.tscn", "Objetos", "Puas4", Vector2(3160, 400), {}],
	["res://scenes/objetos/puas.tscn", "Objetos", "Puas5", Vector2(3176, 400), {}],
	["res://scenes/objetos/puas.tscn", "Objetos", "Puas6", Vector2(3400, 400), {}],
	["res://scenes/objetos/puas.tscn", "Objetos", "Puas7", Vector2(3416, 400), {}],
	["res://scenes/objetos/cartel.tscn", "Objetos", "Cartel1", Vector2(80, 400), {"texto": "CARTEL_1"}],
	# El cartel del doble salto va antes del foso del barranco, no después (PT-01, ronda 1).
	["res://scenes/objetos/cartel.tscn", "Objetos", "Cartel2", Vector2(700, 400), {"texto": "CARTEL_2"}],
	["res://scenes/objetos/cartel.tscn", "Objetos", "Cartel3", Vector2(1760, 400), {"texto": "CARTEL_3"}],
	["res://scenes/objetos/santuario.tscn", "Objetos", "Santuario", Vector2(3780, 400), {}],
	["res://scenes/jugador/caballero.tscn", ".", "Caballero", INICIO, {}],
	["res://scenes/ui/hud.tscn", ".", "Hud", Vector2.ZERO, {}],
	["res://scenes/ui/menu_pausa.tscn", ".", "MenuPausa", Vector2.ZERO, {}],
]
const MONEDAS: Array[Vector2] = [
	Vector2(300, 380), Vector2(320, 380), Vector2(340, 380), Vector2(432, 352),
	Vector2(900, 370), Vector2(920, 370),
	Vector2(1820, 300), Vector2(1820, 260), Vector2(1820, 220), Vector2(1870, 164), Vector2(1960, 164),
	Vector2(2500, 380), Vector2(2520, 380), Vector2(2540, 380),
	Vector2(3150, 370), Vector2(3190, 370), Vector2(3360, 370), Vector2(3380, 370), Vector2(3600, 380), Vector2(3620, 380),
]
## Textos de los carteles de piedra (GDD 2.2): narrativa y tutorial.
const TEXTOS_CARTELES: Dictionary = {
	"CARTEL_1": "Guardián: la sombra robó el Cristal. Muévete con A/D, salta con Espacio y usa tu espada con J.",
	"CARTEL_2": "El salto bendecido te eleva otra vez en el aire (Espacio). La embestida de escudo cruza el abismo (Shift).",
	"CARTEL_3": "El aliento del bosque aún sopla. Entra en la corriente y déjate llevar hacia lo alto.",
}
