#!/usr/bin/env python3
"""Las imagenes de la web, dibujadas desde los datos de la cinta (tools/formatos.py): las zonas, los personajes, el marcador y la pantalla de carga.

Uso: imagenes.py carpeta
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
from vdp import PALETA  # noqa: E402
from PIL import Image  # noqa: E402

P = [tuple(c) for c in PALETA]
FONDO = (70, 70, 110)
FIGURAS = {"heroe": 0, "martillo": 1, "arpia": 3, "roca": 5, "arania": 6, "centauro": 8, "flecha": 9, "serpiente": 10, "espectro": 11, "fuego": 13, "guerrero": 15, "cerdo": 16, "cabeza": 17, "esqueleto": 19, "estatua": 21, "corazon": 22, "fantasma": 24}


def pinta(im, g, x, y, tinta, s=1):
    for (j, i), v in g.items():
        a, b = x + i * s, y + j * s
        if 0 <= a < im.width and 0 <= b < im.height:
            im.paste(tinta if v else P[1], (a, b, a + s, b + s))


def zona(z, con=True):
    """Una zona entera; con: lo que se ve desde el principio, en su sitio. Los demas salen sobre la marcha."""
    m = F.mapa(z)
    im = Image.new("RGB", (8 * len(m[0]), 8 * len(m)))
    ya = {}
    for y, fila in enumerate(m):
        for x, n in enumerate(fila):
            if n not in ya:
                pat, c = F.loseta(n)
                ya[n] = Image.new("RGB", (8, 8))
                for j in range(8):
                    for i in range(8):
                        ya[n].putpixel((i, j), P[(c >> 4 if pat[j] & 0x80 >> i else c & 15) or 1])
            im.paste(ya[n], (x * 8, y * 8))
    for t, y, x in F.lista() if con else ():
        if x // 4864 == z and t in (6, 10, 13, 21):
            pinta(im, F.figura(F.posturas(t)[0]), x % 4864, y, P[15])
    return im


def en_filas(im, k):
    an = -(-im.width // k)
    out = Image.new("RGB", (an, k * (im.height + 10)), (24, 24, 32))
    for i in range(k):
        out.paste(im.crop((i * an, 0, min(im.width, i * an + an), im.height)), (0, i * (im.height + 10)))
    return out


def tira(t, s=3):
    v = F.posturas(t)
    v = [z for i, z in enumerate(v) if z & 0x7FFF not in {y & 0x7FFF for y in v[:i]}]
    gs = [g for g in map(F.figura, v) if g]
    cajas = [(min(x for _y, x in g), min(y for y, _x in g), max(x for _y, x in g) + 1, max(y for y, _x in g) + 1) for g in gs]
    an, al = max(c[2] - c[0] for c in cajas) + 6, max(c[3] - c[1] for c in cajas) + 6
    im = Image.new("RGB", (an * s * len(gs), al * s), FONDO)
    for i, (g, k) in enumerate(zip(gs, cajas)):
        pinta(im, g, (i * an + 3 - k[0]) * s, (al - 3 - k[3]) * s, P[15], s)
    return im


def carga():
    with open(os.path.join(F.RAIZ, "work", "pantalla.raw"), "rb") as f:
        m = f.read()
    im = Image.new("RGB", (256, 192))
    px = im.load()
    for a in range(6144):
        for i in range(8):
            px[(a >> 3 & 31) * 8 + i, (a >> 8) * 8 + (a & 7)] = P[(m[6144 + a] >> 4 if m[a] & 0x80 >> i else m[6144 + a] & 15) or 1]
    return im


def main(c):
    os.makedirs(c, exist_ok=True)

    def g(n, im):
        im.quantize(64, dither=Image.Dither.NONE).save(os.path.join(c, n + ".png"), optimize=True)
    for z in range(4):
        g("zona_%d" % z, zona(z))
        g("zona_%d_vacia" % z, zona(z, False))
        g("mapa_%d" % z, en_filas(zona(z), 5))
    for n, t in FIGURAS.items():
        g("fig_" + n, tira(t))
    carga().resize((512, 384), 0).save(os.path.join(c, "pantalla_carga.png"), optimize=True)


if __name__ == "__main__":
    main(sys.argv[1])
