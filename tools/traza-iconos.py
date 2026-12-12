#!/usr/bin/env python3
"""Convierte los iconos PNG de DatherX en SVG nítidos (y PNG suaves a todos los tamaños).

Los iconos originales se dibujaron pequeños y se ampliaron con "vecino más
cercano", por eso a 48 px o más se ven cuadros. Este script toma el PNG de
mayor tamaño (256 o 512), saca su paleta real (2-4 colores), suaviza un poco
los escalones y traza cada capa con potrace: el resultado se puede escalar a
cualquier tamaño sin pixelarse.

Uso:
  tools/traza-iconos.py <carpeta-del-tema>
"""

import subprocess
import sys
import tempfile
from pathlib import Path

from PIL import Image, ImageFilter

TOLERANCIA = 24          # distancia mínima para considerar otro color
MIN_FRACCION = 0.003     # colores con menos del 0.3 % del área se descartan
SUAVIZADO = 1.3          # radio de desenfoque para redondear los escalones 2x
POTRACE = ["potrace", "-s", "--flat", "--turdsize", "2",
           "--alphamax", "1.2", "--opttolerance", "0.2"]


def paleta(im):
    """Colores principales del dibujo (sin contar píxeles transparentes)."""
    cuenta = {}
    px = im.load()
    ancho, alto = im.size
    for y in range(alto):
        for x in range(ancho):
            r, g, b, a = px[x, y]
            if a < 128:
                continue
            clave = (r // 8 * 8, g // 8 * 8, b // 8 * 8)
            cuenta[clave] = cuenta.get(clave, 0) + 1
    total = sum(cuenta.values()) or 1
    principales = [c for c, n in sorted(cuenta.items(), key=lambda kv: -kv[1])
                   if n / total >= MIN_FRACCION]
    return principales, cuenta


def color_mas_cercano(px, paleta_colores):
    mejor, dist = None, None
    for c in paleta_colores:
        d = sum((a - b) ** 2 for a, b in zip(px, c))
        if dist is None or d < dist:
            mejor, dist = c, d
    return mejor


def traza_capa(im, color, destino):
    """Máscara de un color -> SVG de una sola capa."""
    ancho, alto = im.size
    mascara = Image.new("1", (ancho, alto), 0)
    mpx = mascara.load()
    px = im.load()
    for y in range(alto):
        for x in range(ancho):
            r, g, b, a = px[x, y]
            if a < 128:
                continue
            if sum((u - v) ** 2 for u, v in zip((r, g, b), color)) <= TOLERANCIA ** 2:
                mpx[x, y] = 1
    pgm = destino.with_suffix(".pgm")
    # potrace traza lo NEGRO: la zona del color va en 0 y el resto en 255.
    mascara.convert("L").point(lambda v: 0 if v else 255).save(pgm)
    svg = destino.with_suffix(".svg")
    subprocess.run(POTRACE + ["-o", str(svg), str(pgm)], check=True,
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return svg.read_text()


def cuerpo_svg(texto_svg):
    """Saca el bloque <g ...>...</g> que potrace genera."""
    inicio = texto_svg.find("<g ")
    fin = texto_svg.rfind("</g>")
    if inicio < 0 or fin < 0:
        return ""
    return texto_svg[inicio:fin + 4]


def traza_icono(png, salida_svg):
    original = Image.open(png).convert("RGBA")
    ancho, alto = original.size
    principales, cuenta = paleta(original)
    # Suavizar los escalones del escalado 2x antes de trazar; la paleta se
    # calculó sobre el original, así que sólo salen las capas que de verdad hay.
    im = original.filter(ImageFilter.GaussianBlur(SUAVIZADO))

    simplificada = Image.new("RGBA", (ancho, alto), (0, 0, 0, 0))
    spx = simplificada.load()
    px = im.load()
    cache = {}
    for y in range(alto):
        for x in range(ancho):
            r, g, b, a = px[x, y]
            if a < 128:
                continue
            clave = (r, g, b)
            c = cache.get(clave)
            if c is None:
                c = color_mas_cercano(clave, principales)
                cache[clave] = c
            spx[x, y] = (*c, 255)

    orden = sorted(principales, key=lambda c: -cuenta.get(c, 0))
    capas = []
    with tempfile.TemporaryDirectory() as tmp:
        for i, color in enumerate(orden):
            svg = traza_capa(simplificada, color, Path(tmp) / f"capa{i}")
            cuerpo = cuerpo_svg(svg)
            if not cuerpo:
                continue
            hexa = "#%02x%02x%02x" % color
            cuerpo = cuerpo.replace('fill="#000000"', f'fill="{hexa}"')
            capas.append(cuerpo)

    salida_svg.write_text(
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{ancho}" height="{alto}" '
        f'viewBox="0 0 {ancho} {alto}">\n'
        + "\n".join(capas) + "\n</svg>\n")
    return len(capas)


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        return 2
    tema = Path(sys.argv[1])
    maestro = tema / "256x256" / "apps"
    if not maestro.is_dir():
        maestro = tema / "512x512" / "apps"
    escalable = tema / "scalable" / "apps"
    escalable.mkdir(parents=True, exist_ok=True)
    for png in sorted(maestro.glob("*.png")):
        n = traza_icono(png, escalable / (png.stem + ".svg"))
        print(f"{png.name}: {n} capas -> scalable/apps/{png.stem}.svg")
    return 0


if __name__ == "__main__":
    sys.exit(main())
