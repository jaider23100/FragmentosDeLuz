"""Genera la hoja de sprites de Morvak, el jefe final (HU-40). Arte propio del equipo.

Una tira de 4 cuadros de 32 x 40 px, con la misma silueta encapuchada de la ilustración de la intro:
  0 y 1  flotando (la capa ondea)
  2      atacando (brazos arriba, energía violeta entre las manos)
  3      vulnerable (encorvado, ojos apagados)
Uso: python generar_jefe.py <carpeta_salida>
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ANCHO, ALTO = 32, 40
CONTORNO = (20, 14, 28)
CAPA, CAPA_OSCURA, CAPA_CLARA = (74, 44, 102), (46, 26, 64), (106, 74, 140)
ROSTRO = (12, 8, 16)
OJO, OJO_APAGADO = (255, 90, 122), (110, 50, 70)
ENERGIA, ENERGIA_CLARA = (138, 106, 176), (214, 190, 240)


def cuerpo(d: ImageDraw.ImageDraw, ondea: int, agachado: int) -> None:
    """Capa triangular con capucha; [param ondea] mueve el borde de la capa y [param agachado] la baja."""
    y0 = 6 + agachado
    d.polygon([(16, y0), (27 + ondea, 39), (4 - ondea, 39)], fill=CONTORNO)
    d.polygon([(16, y0 + 1), (26 + ondea, 38), (5 - ondea, 38)], fill=CAPA)
    d.polygon([(16, y0 + 4), (21 + ondea, 38), (16, 38)], fill=CAPA_OSCURA)
    d.line([(16, y0 + 2), (8 - ondea, 37)], fill=CAPA_CLARA)
    d.ellipse([10, y0 - 4, 22, y0 + 8], fill=CONTORNO)
    d.ellipse([11, y0 - 3, 21, y0 + 7], fill=CAPA)
    d.ellipse([13, y0, 19, y0 + 7], fill=ROSTRO)


def ojos(imagen: Image.Image, agachado: int, color) -> None:
    y = 9 + agachado
    for x in (14, 17):
        imagen.putpixel((x, y), color + (255,))


def cuadro(n: int) -> Image.Image:
    imagen = Image.new("RGBA", (ANCHO, ALTO), (0, 0, 0, 0))
    d = ImageDraw.Draw(imagen)
    if n in (0, 1):
        cuerpo(d, ondea=n, agachado=0)
        ojos(imagen, 0, OJO)
    elif n == 2:
        cuerpo(d, ondea=1, agachado=0)
        for lado in (-1, 1):
            d.line([(16 + lado * 5, 16), (16 + lado * 9, 6)], fill=CONTORNO, width=2)
        d.ellipse([12, 0, 20, 8], fill=ENERGIA)
        d.ellipse([14, 2, 18, 6], fill=ENERGIA_CLARA)
        ojos(imagen, 0, OJO)
    else:
        cuerpo(d, ondea=0, agachado=4)
        ojos(imagen, 4, OJO_APAGADO)
    return imagen


def main() -> None:
    salida = Path(sys.argv[1])
    salida.mkdir(parents=True, exist_ok=True)
    hoja = Image.new("RGBA", (ANCHO * 4, ALTO), (0, 0, 0, 0))
    for n in range(4):
        hoja.paste(cuadro(n), (n * ANCHO, 0))
    hoja.save(salida / "morvak.png")
    print("morvak:", salida / "morvak.png")


if __name__ == "__main__":
    main()
