"""Genera las texturas de efectos visuales de Fragmentos de Luz. Arte propio del equipo.

halo.png: resplandor de 32 x 32 px en anillos escalonados (sin degradado suave, para que siga
siendo pixel art). Es blanco: el color lo pone el nodo con modulate y se suma a la imagen
con mezcla aditiva.
Uso: python generar_efectos.py <carpeta_salida>
"""
import math
import sys
from pathlib import Path

from PIL import Image

TAMANO = 32
# (radio máximo en px, opacidad 0-255): del centro hacia afuera.
ANILLOS = [(3.5, 200), (6.5, 120), (10.5, 64), (15.5, 26)]


def halo() -> Image.Image:
    im = Image.new("RGBA", (TAMANO, TAMANO), (0, 0, 0, 0))
    centro = (TAMANO - 1) / 2
    for y in range(TAMANO):
        for x in range(TAMANO):
            distancia = math.hypot(x - centro, y - centro)
            for radio, alfa in ANILLOS:
                if distancia <= radio:
                    im.putpixel((x, y), (255, 255, 255, alfa))
                    break
    return im


def main() -> None:
    salida = Path(sys.argv[1])
    salida.mkdir(parents=True, exist_ok=True)
    halo().save(salida / "halo.png")
    print("efecto:", salida / "halo.png")


if __name__ == "__main__":
    main()
