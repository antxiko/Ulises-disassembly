#!/usr/bin/env python3
"""Los GIF: el juego ejecutado (tools/maquina.py) y las imagenes que pinta el haz, a su ritmo (50 cuadros por segundo).

En casi todas se lleva al heroe a un sitio (tools/partida.py, lleva) y desde ahi se juega con las teclas. TOCADO dice lo que se escribe en la memoria.
Uso: escenas.py carpeta [escena ...]
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pantalla  # noqa: E402
import partida as P  # noqa: E402
from maquina import VUELTA  # noqa: E402


class Camara:
    def __init__(self, g, borde=0):
        self.g, self.im, self.t, self.k, self.borde = g, [], [], 0, borde   # borde: puntos de borde que se ven alrededor

    def foto(self):
        i = np.frombuffer(bytes(self.g.cuadro), np.uint8).reshape(192, 256)
        if self.borde:
            i = np.pad(i, self.borde, constant_values=self.g.vr[7] & 15 or 1)
        if not self.im or (i != self.im[-1]).any():
            self.im.append(i.copy())
            self.t.append(self.k)
        self.k += 1

    def cuadros(self, n):
        for _ in range(n):
            self.g.un_cuadro()
            self.foto()

    def hasta(self, *pcs, tope=20000):
        """Hasta que el juego pase por una de esas direcciones."""
        for _ in range(tope):
            r = self.g.un_cuadro(*pcs)
            if r is not None and r in pcs:
                return r
            self.foto()
        raise RuntimeError("no llega a " + " ".join("%04X" % p for p in pcs))

    def vueltas(self, n=1):
        for _ in range(n):
            self.hasta(VUELTA)

    def guarda(self, ruta, escala=2, cola=1.0):
        """El GIF cuenta en centesimas y un cuadro son dos."""
        t = [2 * k for k in self.t] + [2 * self.k + int(100 * cola)]
        ims = [pantalla.a_imagen(i, escala) for i in self.im]
        ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=[10 * (b - a) for a, b in zip(t, t[1:])], loop=0, disposal=1, optimize=False)
        print("%-26s %5d imagenes %6.1f s %6d KB" % (os.path.basename(ruta), len(ims), t[-1] / 100, os.path.getsize(ruta) // 1024), flush=True)


def en(x, y, vueltas, j=None, antes=0, lado=0, sin_perder=False):
    """El heroe puesto en ese sitio, y desde ahi se juega con las teclas; antes: vueltas que no se graban."""
    def f(c):
        g, b = c.g, j or P.Jugador()
        P.lleva(g, x, y, lado)
        if sin_perder:
            g.mem[P.PIERDE] = 0
        for _ in range(antes):
            b.una(g)
        for _ in range(vueltas):
            b.una(g, c.vueltas)
    return P.partida, f, "donde esta el heroe" + (", y que no pierda vidas" if sin_perder else "")


class Guion:
    """Las teclas, una lista de (teclas, vueltas); al acabar, quieto"""

    def __init__(self, *pasos):
        self.v = [t for t, n in pasos for _ in range(n)]

    def una(self, g, vuelta=None):
        g.pulsa(*(self.v.pop(0) if self.v else ()))
        (vuelta or g.vueltas)(1)
        g.pulsa()


def titulo(c):
    c.cuadros(900)


def salida(c):
    b = P.Jugador("P")
    for _ in range(120):
        b.una(c.g, c.vueltas)


def final(c):
    """La estatua numero doce."""
    c.g.mem[P.ESTATUAS] = 11
    P.lleva(c.g, 13310, 76)
    c.g.mem[P.PIERDE] = 0
    b = P.Jugador("P", a=())
    for _ in range(14):
        b.una(c.g, c.vueltas)
    c.vueltas(170)


def game_over(c):
    c.g.mem[P.VIDAS] = 1
    P.lleva(c.g, 700, 0)
    b = P.Jugador(a=())
    for _ in range(110):
        b.una(c.g, c.vueltas)


def pierde(c):
    P.lleva(c.g, 700, 0)
    b = P.Jugador(a=())
    for _ in range(45):
        b.una(c.g, c.vueltas)


NADA, D, I, S, A, F_ = (), ("P",), ("O",), ("Q",), ("A",), ("espacio",)
ESCENAS = {
    "titulo": ((lambda: P.recien(30)), titulo, "nada"), "salida": (P.partida, salida, "nada"), "final": (P.partida, final, "donde esta el heroe, y las estatuas que lleva"),
    "game_over": (P.partida, game_over, "donde esta el heroe, y las vidas"), "pierde": (P.partida, pierde, "donde esta el heroe"),
    "cuerda": en(1086, 22, 50, Guion((NADA, 3), (A, 8), (S, 14), (("P", "Q"), 4), (NADA, 20))), "tendida": en(8000, 24, 60, Guion((NADA, 5), (D, 45))),
    "agua": en(3960, 0, 36, Guion((D, 36))), "arpia": en(700, 0, 90), "roca": en(5300, 24, 80), "centauro": en(6000, 20, 90), "serpiente": en(4450, 44, 130, P.Jugador(a=(10,), lejos=160), sin_perder=True), "arania": en(1158, 40, 45, Guion((NADA, 4), (S, 10))),
    "guerrero": en(13400, 60, 110, P.Jugador(a=(15, 16)), sin_perder=True), "fantasma": en(9960, 0, 100), "fuego": en(16120, 50, 60, P.Jugador(a=(19, 20))), "esqueleto": en(17100, 40, 110), "estatua": en(13270, 76, 40, P.Jugador("P")),
    "tormenta": en(4330, 44, 70, sin_perder=True), "zona": en(4660, 60, 70, Guion((NADA, 3), (S, 60))),
}


TOCADO = {k: v[2] for k, v in ESCENAS.items()}


def main(d, cuales):
    os.makedirs(d, exist_ok=True)
    for n in cuales or ESCENAS:
        monta, juega, _t = ESCENAS[n]
        c = Camara(monta())
        try:
            juega(c)
        except (AssertionError, RuntimeError, StopIteration) as e:
            print("MAL", n, repr(e))
        if c.im:
            c.guarda(os.path.join(d, n + ".gif"))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
