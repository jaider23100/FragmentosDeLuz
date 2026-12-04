extends RefCounted
## Datos del nivel 2 · Cuevas de Valdoria para herramientas/nivel/construir_nivel.gd (HU-35).
##
## Recorrido de 3200 px en cuatro zonas: (1) entrada con la primera lámpara en una repisa;
## (2) abismo que se cruza con dos plataformas móviles; (3) galería con murciélagos y una corriente
## de viento que sube a la segunda lámpara; (4) ascenso con una plataforma vertical hasta la tercera
## lámpara, púas y la salida. Dificultad por zona: 2, 3, 4, 3-4.

const RUTA_NIVEL: String = "res://scenes/niveles/nivel_cuevas.tscn"
const NOMBRE_RAIZ: String = "NivelCuevas"
const SCRIPT_NIVEL: String = "res://scripts/niveles/nivel_cuevas.gd"
## Propiedades exportadas del script del nivel que cambian respecto de los valores por defecto.
const PROPIEDADES_NIVEL: Dictionary = {
	"total_objetivos": 3,
	"nombre_objetivo": "lámpara",
	"color_oscuridad": Color(0.42, 0.44, 0.58),
	"limites_camara": Rect2i(0, 0, 3200, 440),
}
const ANCHO_TILES: int = 200
const COLOR_FONDO: Color = Color(0.09, 0.1, 0.13)
## La cueva no tiene fondo con paralaje: el techo de roca y la oscuridad cierran el espacio.
const CAPAS_FONDO: Array = []

## Terreno: [columna inicial, columna final, fila superior, fila inferior, estilo]
const TERRENO: Array = [
	[0, 55, 25, 29, "piedra"],      # zona 1: entrada
	[30, 34, 22, 22, "piedra"],     # repisa de la lámpara 1
	[85, 135, 25, 29, "piedra"],    # zona 3: galería (entre las columnas 56 y 84 está el abismo)
	[115, 124, 11, 11, "piedra"],   # repisa alta de la lámpara 2, a la derecha del viento (como en el bosque)
	[142, 199, 25, 29, "piedra"],   # zona 4: ascenso y salida (entre 136 y 141, hueco de doble salto)
	[170, 176, 16, 16, "piedra"],   # repisa de la lámpara 3 (se llega con la plataforma vertical)
	[0, 199, 0, 1, "piedra"],       # techo de la cueva
	[-1, -1, 0, 29, "piedra"],      # pared izquierda
	[200, 200, 0, 29, "piedra"],    # pared derecha
]
## La cueva no tiene árboles ni arbustos.
const ARBOLES: Array[Vector2i] = []
const ARBUSTOS: Array[Vector2i] = []

const INICIO: Vector2 = Vector2(40, 392)
## Instancias: [ruta de la escena, nodo padre, nombre, posición, propiedades]
const INSTANCIAS: Array = [
	["res://scenes/enemigos/slime.tscn", "Enemigos", "Slime1", Vector2(400, 396), {}],
	["res://scenes/enemigos/slime.tscn", "Enemigos", "Slime2", Vector2(1500, 396), {}],
	["res://scenes/enemigos/slime.tscn", "Enemigos", "Slime3", Vector2(2950, 396), {}],
	["res://scenes/enemigos/murcielago.tscn", "Enemigos", "Murcielago1", Vector2(1700, 320), {}],
	["res://scenes/enemigos/murcielago.tscn", "Enemigos", "Murcielago2", Vector2(2050, 300), {}],
	["res://scenes/enemigos/murcielago.tscn", "Enemigos", "Murcielago3", Vector2(3000, 300), {}],
	# Checkpoint antes del abismo: si cae, no repite la zona 1 (PT-02, ronda 1).
	["res://scenes/objetos/checkpoint.tscn", "Objetos", "CheckpointAbismo", Vector2(800, 393), {}],
	["res://scenes/objetos/checkpoint.tscn", "Objetos", "Checkpoint1", Vector2(1420, 393), {}],
	["res://scenes/objetos/checkpoint.tscn", "Objetos", "Checkpoint2", Vector2(2330, 393), {}],
	["res://scenes/objetos/lampara.tscn", "Objetos", "Lampara1", Vector2(520, 352), {}],
	["res://scenes/objetos/lampara.tscn", "Objetos", "Lampara2", Vector2(1940, 176), {}],
	["res://scenes/objetos/lampara.tscn", "Objetos", "Lampara3", Vector2(2790, 256), {}],
	["res://scenes/objetos/plataforma_movil.tscn", "Objetos", "Plataforma1", Vector2(936, 400), {"recorrido": Vector2(128, 0), "duracion": 2.2}],
	["res://scenes/objetos/plataforma_movil.tscn", "Objetos", "Plataforma2", Vector2(1150, 392), {"recorrido": Vector2(144, 0), "duracion": 2.5}],  # llega a 42 px de la galería: salto simple (PT-02)
	["res://scenes/objetos/plataforma_movil.tscn", "Objetos", "Plataforma3", Vector2(2680, 392), {"recorrido": Vector2(0, -128), "duracion": 2.4}],
	["res://scenes/objetos/viento.tscn", "Objetos", "Viento", Vector2(1820, 400), {"tamano": Vector2(40, 232)}],
	["res://scenes/objetos/puas.tscn", "Objetos", "Puas1", Vector2(2600, 400), {}],
	["res://scenes/objetos/puas.tscn", "Objetos", "Puas2", Vector2(2616, 400), {}],
	["res://scenes/objetos/cartel.tscn", "Objetos", "Cartel1", Vector2(80, 400), {"texto": "CARTEL_1"}],
	["res://scenes/objetos/cartel.tscn", "Objetos", "Cartel2", Vector2(850, 400), {"texto": "CARTEL_2"}],
	["res://scenes/objetos/cartel.tscn", "Objetos", "Cartel3", Vector2(2400, 400), {"texto": "CARTEL_3"}],
	["res://scenes/objetos/salida.tscn", "Objetos", "Salida", Vector2(3140, 400), {}],
	["res://scenes/jugador/caballero.tscn", ".", "Caballero", INICIO, {}],
	["res://scenes/ui/hud.tscn", ".", "Hud", Vector2.ZERO, {}],
	["res://scenes/ui/menu_pausa.tscn", ".", "MenuPausa", Vector2.ZERO, {}],
]
const MONEDAS: Array[Vector2] = [
	Vector2(260, 380), Vector2(280, 380), Vector2(500, 330), Vector2(540, 330),
	Vector2(1000, 360), Vector2(1200, 350),
	Vector2(1820, 320), Vector2(1820, 280), Vector2(1820, 240), Vector2(1870, 160), Vector2(1990, 160),
	Vector2(2220, 360), Vector2(2680, 300), Vector2(2680, 260), Vector2(3060, 380), Vector2(3080, 380),
]
## Textos de los carteles de piedra del nivel 2: narrativa y ayudas de las mecánicas nuevas.
const TEXTOS_CARTELES: Dictionary = {
	"CARTEL_1": "Guardián: la sombra apagó las tres lámparas de cristal. Enciéndelas tocándolas y busca la salida.",
	"CARTEL_2": "Las losas antiguas aún se mueven. Espera a que se acerquen y salta sobre ellas.",
	"CARTEL_3": "La última lámpara está en lo alto. Súbete a la losa que asciende.",
}
