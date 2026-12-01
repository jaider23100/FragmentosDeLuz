"""Genera las capas del fondo con paralaje del Bosque Marchito. Arte propio del equipo.

Tres tiras de 640 x 220 px que se repiten sin costura a lo ancho (la parte de arriba es transparente
para que se vea el cielo, que es el ColorRect del nivel):
  fondo_lejano.png  montañas y bruma (la capa más clara: queda más lejos)
  fondo_medio.png   árboles secos con ramas peladas
  fondo_cercano.png línea de arbustos y troncos (la más oscura)
Uso: python generar_fondos.py <carpeta_salida>
"""
import random
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ANCHO, ALTO = 640, 220
CIELO = (46, 59, 50)  # #2E3B32, color del ColorRect del nivel
LEJANO, BRUMA = (58, 72, 66), (52, 66, 59)
MEDIO, MEDIO_BORDE = (37, 48, 41), (42, 54, 46)
CERCANO = (26, 34, 29)


def repetido(dibujar, x: float) -> None:
    """Dibuja una figura en x y en x ± ANCHO para que la tira empalme sin costura."""
    for desplazamiento in (-ANCHO, 0, ANCHO):
        dibujar(x + desplazamiento)


def capa_lejana(azar: random.Random) -> Image.Image:
    im = Image.new("RGBA", (ANCHO, ALTO), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Cordillera: se suman ondas cuyo período divide a 640, así el borde empalma.
    import math
    fases = [azar.uniform(0, 6.28) for _ in range(3)]
    cimas = []
    for x in range(ANCHO):
        t = x / ANCHO * 2 * math.pi
        y = 120 - 28 * math.sin(2 * t + fases[0]) - 14 * math.sin(5 * t + fases[1]) - 6 * math.sin(11 * t + fases[2])
        cimas.append(int(y))
    for x, y in enumerate(cimas):
        d.line((x, y, x, ALTO), fill=LEJANO)
    # Bruma baja: una franja un poco más oscura con borde irregular.
    for x in range(ANCHO):
        y = 170 + int(3 * math.sin(x / ANCHO * 2 * math.pi * 8))
        d.line((x, y, x, ALTO), fill=BRUMA)
    return im


def _rama(d, x: float, y: float, angulo: float, largo: float, grosor: int, nivel: int, azar: random.Random, color) -> None:
    import math
    x2 = x + math.cos(angulo) * largo
    y2 = y + math.sin(angulo) * largo
    d.line((round(x), round(y), round(x2), round(y2)), fill=color, width=max(1, grosor))
    if nivel == 0:
        return
    for lado in (-1, 1):
        giro = lado * azar.uniform(0.35, 0.7)
        _rama(d, x2, y2, angulo + giro, largo * azar.uniform(0.55, 0.75), grosor - 1, nivel - 1, azar, color)


def arbol_seco(d: ImageDraw.ImageDraw, x: float, base: int, alto: int, azar: random.Random, color) -> None:
    """Árbol sin hojas: tronco que se ensancha abajo y ramas que se bifurcan (pixel art sin suavizado)."""
    import math
    x = round(x)
    grosor = max(2, alto // 30)
    tronco = alto * 0.55
    d.polygon([(x - grosor, base), (x + grosor, base), (x + 1, base - tronco), (x - 1, base - tronco)], fill=color)
    inclinacion = azar.uniform(-0.15, 0.15)
    _rama(d, x, base - tronco, -math.pi / 2 + inclinacion, alto * 0.25, grosor - 1, 3, azar, color)
    # Una rama baja suelta para que no todos los árboles sean iguales.
    lado = azar.choice((-1, 1))
    _rama(d, x, base - tronco * azar.uniform(0.45, 0.7), -math.pi / 2 + lado * 0.9, alto * 0.18, 1, 2, azar, color)


def capa_media(azar: random.Random) -> Image.Image:
    im = Image.new("RGBA", (ANCHO, ALTO), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    x = 10
    while x < ANCHO:
        alto = azar.randint(90, 150)
        semilla = azar.random()
        repetido(lambda px, a=alto, s=semilla: arbol_seco(d, px, ALTO, a, random.Random(s), MEDIO), x)
        x += azar.randint(55, 95)
    # Suelo lejano para que los troncos no floten.
    d.rectangle((0, ALTO - 14, ANCHO, ALTO), fill=MEDIO)
    for px in range(0, ANCHO, 4):
        d.point((px, ALTO - 15), fill=MEDIO_BORDE)
    return im


def capa_cercana(azar: random.Random) -> Image.Image:
    im = Image.new("RGBA", (ANCHO, ALTO), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # Arbustos: montículos de círculos pixelados.
    x = 0
    while x < ANCHO:
        radio = azar.randint(10, 22)
        alto = azar.randint(30, 52)
        repetido(lambda px, r=radio, a=alto: d.ellipse((px - r, ALTO - a, px + r, ALTO - a + 2 * r), fill=CERCANO), x)
        x += azar.randint(14, 30)
    d.rectangle((0, ALTO - 34, ANCHO, ALTO), fill=CERCANO)
    # Algunos troncos gruesos que asoman por encima.
    x = 40
    while x < ANCHO:
        alto = azar.randint(70, 110)
        semilla = azar.random()
        repetido(lambda px, a=alto, s=semilla: arbol_seco(d, px, ALTO - 20, a, random.Random(s), CERCANO), x)
        x += azar.randint(150, 230)
    return im


def main() -> None:
    salida = Path(sys.argv[1])
    salida.mkdir(parents=True, exist_ok=True)
    azar = random.Random(19)  # semilla fija: el fondo sale igual cada vez
    for nombre, im in (("fondo_lejano", capa_lejana(azar)), ("fondo_medio", capa_media(azar)),
                       ("fondo_cercano", capa_cercana(azar))):
        im.save(salida / f"{nombre}.png")
        print("capa:", salida / f"{nombre}.png")


if __name__ == "__main__":
    main()
