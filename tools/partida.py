"""Empezar una partida, llevar al heroe a un sitio, mirar las fichas y un jugador que solo tira martillos."""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
from maquina import Maquina  # noqa: E402

HEROE, FICHAS, PASO, MARTILLO = 0x98C3, 0x98D4, 0x11, 0x997E
VIDAS, ESTATUAS, RESPIRO, ZONA, COLUMNA, PIERDE, SERPIENTE, ESTADO = 0x9860, 0x9861, 0x9862, 0x985C, 0x8D7C, 0x8D5D, 0x986F, 0x98C6
TITULO, FINAL, GAME_OVER, SERPIENTE_ROTA = 0x010A, 0x2CD9, 0x2F28, 0x305D
ENEMIGOS = (3, 5, 8, 9, 10, 11, 12, 15, 16, 19, 20, 24)


def cuadros(g, n):
    for _ in range(n):
        g.un_cuadro()


def recien(espera=60):
    g = Maquina().carga()
    cuadros(g, espera)
    return g


def partida(vueltas=3):
    """El espacio en el titulo."""
    g = recien()
    g.pulsa("espacio")
    for _ in range(400):
        g.vueltas()
        if not g.mem[0x9851]:
            break
    g.pulsa()
    g.vueltas(vueltas)
    return g


def pon2(g, a, v):
    g.mem[a], g.mem[a + 1] = v & 255, v >> 8 & 255


def lleva(g, x, y, lado=0):
    """El heroe a ese sitio del juego (X de 0 a 19455), con las rutinas del juego: coloca_en_zona."""
    z = x // 4864
    g.mem[0x985D] = z
    col = max(608 * z, min(608 * z + 576, x // 8 - 16))
    # lo que habia en marcha se apaga
    for k in range(10):
        f = FICHAS + PASO * k
        for j in range(PASO):
            g.mem[f + j] = 0
    lista = g.w(0x33DD)
    while g.mem[lista] != 0xFF:                               # las cosas del nivel, otra vez en su sitio
        g.mem[lista] = 0x80
        lista += 6
    g.llama(0x2C3F, a=0, bc=col, de=x, ix=HEROE)
    h = HEROE
    g.mem[h + 0xC], g.mem[h + 3], g.mem[h + 1], g.mem[h + 8], g.mem[h + 9] = y & 255, 5, 4 if lado else 0, 0, 0
    pon2(g, 0x9853, x)                                        # y donde reaparece si muere
    g.mem[0x9855] = y & 255
    pon2(g, 0x9856, col)
    g.mem[0x9858] = z
    g.mem[RESPIRO] = 0
    g.vueltas(1)


def fichas(g):
    """[(direccion, tipo, estado, X en el juego, Y, X en la pantalla)] de los que se ven"""
    r = []
    for k in range(10):
        f = FICHAS + PASO * k
        if g.mem[f] & 0x80 and not g.mem[f] & 0x24:
            x, y = g.w(f + 0xD), g.mem[f + 0xC]
            r.append((f, g.mem[f + 0xB], g.mem[f + 3], x, y - 256 if y > 200 else y, x - 8 * g.w(COLUMNA)))
    return r


def heroe(g):
    y = g.mem[HEROE + 0xC]
    return g.w(HEROE + 0xD), y - 256 if y > 200 else y, g.mem[ESTADO]


class Jugador:
    """Se queda en su sitio y tira el martillo a lo que se acerca; con anda, ademas camina hacia ese lado."""

    def __init__(self, anda=None, a=ENEMIGOS, lejos=110, salta=()):
        self.anda, self.a, self.lejos, self.salta, self.k = anda, a, lejos, salta, 0

    def una(self, g, vuelta=None):
        v = vuelta or g.vueltas
        x, y, e = heroe(g)
        self.k += 1
        c = sorted((abs(f[3] - x), f) for f in fichas(g) if f[1] in self.a and abs(f[3] - x) < self.lejos and abs(f[4] - y) < 26)
        lado = 1 if g.mem[HEROE + 1] & 4 else 0
        if c and e == 0 and not g.mem[MARTILLO] & 0x80:
            hacia = 1 if c[0][1][3] < x else 0
            g.pulsa("espacio") if hacia == lado else g.pulsa("O" if hacia else "P")
        elif self.anda:
            g.pulsa(self.anda, "Q") if x in self.salta else g.pulsa(self.anda)
        else:
            g.pulsa()
        v(1)
        g.pulsa()
